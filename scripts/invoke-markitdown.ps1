[CmdletBinding()]
param(
    [ValidateSet("local", "ocr", "azure-cu")]
    [string]$Mode = "local",

    [Parameter(Mandatory = $true)]
    [string]$InputPath,

    [string]$OutputPath,
    [string]$Extension,
    [string]$CuEndpoint,
    [string]$CuAnalyzer,
    [string]$CuFileTypes,
    [ValidateSet("", "openai")]
    [string]$LlmClient = $env:MARKITDOWN_LLM_CLIENT,
    [string]$LlmModel = $env:MARKITDOWN_LLM_MODEL
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$safeWrapper = Join-Path $scriptRoot "markitdown-safe.ps1"
$normalizerScript = Join-Path $scriptRoot "normalize-markitdown-output.py"
if (-not (Test-Path -LiteralPath $safeWrapper)) {
    throw "MarkItDown wrapper not found at $safeWrapper"
}
if (-not (Test-Path -LiteralPath $normalizerScript)) {
    throw "MarkItDown normalizer not found at $normalizerScript"
}

if (-not (Test-Path -LiteralPath $InputPath)) {
    throw "Input file not found: $InputPath"
}

$resolvedInputPath = (Resolve-Path -LiteralPath $InputPath).Path
$resolvedOutputPath = $null
if ($OutputPath) {
    $parentDir = Split-Path -Parent $OutputPath
    if ($parentDir -and -not (Test-Path -LiteralPath $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }
    $resolvedOutputPath = $OutputPath
}

switch ($Mode) {
    "local" {
        $args = @($resolvedInputPath)
        if ($resolvedOutputPath) {
            $args += @("-o", $resolvedOutputPath)
        }
        if ($Extension) {
            $args += @("--extension", $Extension)
        }
        & $safeWrapper @args
    }
    "azure-cu" {
        $resolvedEndpoint = if ($CuEndpoint) { $CuEndpoint } else { $env:AZURE_CONTENT_UNDERSTANDING_ENDPOINT }
        if (-not $resolvedEndpoint) {
            throw "Content Understanding endpoint is required. Set -CuEndpoint or AZURE_CONTENT_UNDERSTANDING_ENDPOINT."
        }

        $args = @($resolvedInputPath, "--use-cu", "--cu-endpoint", $resolvedEndpoint)
        if ($resolvedOutputPath) {
            $args += @("-o", $resolvedOutputPath)
        }
        if ($Extension) {
            $args += @("--extension", $Extension)
        }
        if ($CuAnalyzer) {
            $args += @("--cu-analyzer", $CuAnalyzer)
        }
        if ($CuFileTypes) {
            $args += @("--cu-file-types", $CuFileTypes)
        }

        & $safeWrapper @args
    }
    "ocr" {
        if (-not $LlmClient -or -not $LlmModel) {
            Write-Warning "OCR mode selected without MARKITDOWN_LLM_CLIENT and MARKITDOWN_LLM_MODEL. OCR may be skipped and the standard converter may be used instead."
        } elseif ($LlmClient -ne "openai") {
            throw "Unsupported LLM client '$LlmClient'. This wrapper currently supports only 'openai'."
        } elseif (-not $env:OPENAI_API_KEY) {
            Write-Warning "OPENAI_API_KEY is not set. OCR may be skipped and the standard converter may be used instead."
        }

        $tempPy = [System.IO.Path]::ChangeExtension([System.IO.Path]::GetTempFileName(), ".py")
        $ocrOutputPath = $resolvedOutputPath
        if (-not $ocrOutputPath) {
            $ocrOutputPath = Join-Path ([System.IO.Path]::GetTempPath()) ("markitdown-ocr-" + [System.Guid]::NewGuid().ToString("N") + ".md")
        }
        try {
            $pythonSource = @'
import pathlib
import sys

from markitdown import MarkItDown

input_path = sys.argv[1]
output_path = sys.argv[2] if len(sys.argv) > 2 and sys.argv[2] else None
llm_client_name = sys.argv[3] if len(sys.argv) > 3 and sys.argv[3] else None
llm_model = sys.argv[4] if len(sys.argv) > 4 and sys.argv[4] else None

kwargs = {"enable_plugins": True}

if llm_client_name and llm_model:
    if llm_client_name != "openai":
        raise SystemExit(f"Unsupported llm client: {llm_client_name}")
    from openai import OpenAI
    kwargs["llm_client"] = OpenAI()
    kwargs["llm_model"] = llm_model

result = MarkItDown(**kwargs).convert(input_path)
text = getattr(result, "text_content", None)
if text is None:
    text = getattr(result, "markdown", "")

pathlib.Path(output_path).write_text(text, encoding="utf-8")
'@
            Set-Content -LiteralPath $tempPy -Value $pythonSource -Encoding UTF8
            $ocrArgs = @($tempPy, $resolvedInputPath, $ocrOutputPath, $LlmClient, $LlmModel)
            & python @ocrArgs
            if ($LASTEXITCODE -ne 0) {
                throw "OCR conversion exited with code $LASTEXITCODE"
            }

            & python $normalizerScript --input $ocrOutputPath --in-place
            if ($LASTEXITCODE -ne 0) {
                throw "OCR normalization exited with code $LASTEXITCODE"
            }

            if (-not $resolvedOutputPath) {
                [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
                [System.IO.File]::ReadAllText($ocrOutputPath, [System.Text.Encoding]::UTF8)
            }
        }
        finally {
            if (Test-Path -LiteralPath $tempPy) {
                Remove-Item -LiteralPath $tempPy -Force
            }
            if (-not $resolvedOutputPath -and $ocrOutputPath -and (Test-Path -LiteralPath $ocrOutputPath)) {
                Remove-Item -LiteralPath $ocrOutputPath -Force
            }
        }
    }
}
