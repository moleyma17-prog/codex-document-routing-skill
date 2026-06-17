[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$InputPath,

    [Parameter(Mandatory = $true)]
    [string]$ExpectedText
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$wrapperScript = Join-Path $scriptRoot "markitdown-safe.ps1"

$resolvedInputPath = (Resolve-Path -LiteralPath $InputPath).Path
$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("markitdown-test-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

try {
    $asciiPdf = Join-Path $tempDir "sample.pdf"
    $redirectedOutput = Join-Path $tempDir "redirected.md"

    Copy-Item -LiteralPath $resolvedInputPath -Destination $asciiPdf -Force

    $command = @"
[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
& '$wrapperScript' '$asciiPdf' > '$redirectedOutput'
"@

    powershell -NoLogo -Command $command
    if ($LASTEXITCODE -ne 0) {
        throw "Validation command failed with code $LASTEXITCODE"
    }

    $bytes = [System.IO.File]::ReadAllBytes($redirectedOutput)
    $content = $null
    foreach ($encoding in @(
        (New-Object System.Text.UTF8Encoding($false, $true)),
        (New-Object System.Text.UnicodeEncoding($false, $true, $true))
    )) {
        try {
            $content = $encoding.GetString($bytes)
            break
        }
        catch {
        }
    }

    if (-not $content) {
        throw "Unable to decode redirected Markdown output."
    }

    if ($content.Contains([char]0xFFFD)) {
        throw "Redirected Markdown still contains replacement characters."
    }

    if ($content -notmatch [Regex]::Escape($ExpectedText)) {
        throw "Expected text '$ExpectedText' was not found in redirected Markdown output."
    }

    Write-Output "PASS"
}
finally {
    if (Test-Path -LiteralPath $tempDir) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force
    }
}
