[CmdletBinding()]
param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Arguments
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$normalizerScript = Join-Path $scriptRoot "normalize-markitdown-output.py"
$markitdownExe = $env:MARKITDOWN_EXE
if (-not $markitdownExe) {
    $markitdownCommand = Get-Command "markitdown.exe" -ErrorAction SilentlyContinue
    if (-not $markitdownCommand) {
        $markitdownCommand = Get-Command "markitdown" -ErrorAction SilentlyContinue
    }
    if ($markitdownCommand) {
        $markitdownExe = $markitdownCommand.Source
    }
}
if (-not (Test-Path -LiteralPath $markitdownExe)) {
    throw "MarkItDown executable not found. Set MARKITDOWN_EXE or install markitdown so it is available on PATH."
}
if (-not (Test-Path -LiteralPath $normalizerScript)) {
    throw "MarkItDown normalizer not found at $normalizerScript"
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[Console]::InputEncoding = $utf8NoBom
[Console]::OutputEncoding = $utf8NoBom
$OutputEncoding = $utf8NoBom

function Test-HasOutputArgument {
    param([string[]]$CliArgs)

    for ($i = 0; $i -lt $CliArgs.Count; $i++) {
        $arg = $CliArgs[$i]
        if ($arg -eq "-o" -or $arg -eq "--output") {
            return $true
        }
        if ($arg.StartsWith("--output=")) {
            return $true
        }
    }

    return $false
}

function Get-OutputPathArgument {
    param([string[]]$CliArgs)

    for ($i = 0; $i -lt $CliArgs.Count; $i++) {
        $arg = $CliArgs[$i]
        if (($arg -eq "-o" -or $arg -eq "--output") -and $i + 1 -lt $CliArgs.Count) {
            return $CliArgs[$i + 1]
        }
        if ($arg.StartsWith("--output=")) {
            return $arg.Substring("--output=".Length)
        }
    }

    return $null
}

function Normalize-MarkdownFile {
    param([string]$Path)

    & python $normalizerScript --input $Path --in-place
    $exitCode = $LASTEXITCODE
    $global:LASTEXITCODE = $exitCode
    if ($exitCode -ne 0) {
        throw "MarkItDown normalization exited with code $exitCode"
    }
}

function Invoke-MarkItDownViaTempFile {
    param([string[]]$CliArgs)

    $tempOutputPath = Join-Path ([System.IO.Path]::GetTempPath()) ("markitdown-" + [System.Guid]::NewGuid().ToString("N") + ".md")
    try {
        & $markitdownExe @CliArgs -o $tempOutputPath
        $exitCode = $LASTEXITCODE
        $global:LASTEXITCODE = $exitCode
        if ($exitCode -ne 0) {
            throw "MarkItDown exited with code $exitCode"
        }

        Normalize-MarkdownFile -Path $tempOutputPath
        [System.IO.File]::ReadAllText($tempOutputPath, $utf8NoBom)
    }
    finally {
        if (Test-Path -LiteralPath $tempOutputPath) {
            Remove-Item -LiteralPath $tempOutputPath -Force
        }
    }
}

function Invoke-MarkItDownProcess {
    param([string[]]$CliArgs)

    $previousPythonWarnings = $env:PYTHONWARNINGS
    $env:PYTHONWARNINGS = "ignore::RuntimeWarning"
    try {
        if (Test-HasOutputArgument -CliArgs $CliArgs) {
            $outputPath = Get-OutputPathArgument -CliArgs $CliArgs
            & $markitdownExe @CliArgs
            $global:LASTEXITCODE = $LASTEXITCODE
            if ($LASTEXITCODE -ne 0) {
                throw "MarkItDown exited with code $LASTEXITCODE"
            }
            if ($outputPath) {
                Normalize-MarkdownFile -Path $outputPath
            }
        }
        else {
            Invoke-MarkItDownViaTempFile -CliArgs $CliArgs
        }
    }
    finally {
        if ($null -eq $previousPythonWarnings) {
            Remove-Item Env:PYTHONWARNINGS -ErrorAction SilentlyContinue
        }
        else {
            $env:PYTHONWARNINGS = $previousPythonWarnings
        }
    }
}

Invoke-MarkItDownProcess -CliArgs $Arguments
