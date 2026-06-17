[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$normalizer = Join-Path $scriptRoot "normalize-markitdown-output.py"
if (-not (Test-Path -LiteralPath $normalizer)) {
    throw "Normalizer script not found at $normalizer"
}

$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("markitdown-normalization-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

try {
    $inputPath = Join-Path $tempDir "symbols.md"
    $outputPath = Join-Path $tempDir "normalized.md"
    $tau = [char]0xF074
    $alpha = [char]0xF061
    $omega = [char]0xF077
    $pi = [char]0xF070
    $equals = [char]0xF03D
    $minus = [char]0xF02D
    $tauOut = [char]0x03C4
    $alphaOut = [char]0x03B1
    $omegaOut = [char]0x03C9
    $piOut = [char]0x03C0

    $sample = "R ($tau) ${equals}e ${minus}${alpha}${tau} cos${omega}${tau}; 2${pi}"
    [System.IO.File]::WriteAllText($inputPath, $sample, (New-Object System.Text.UTF8Encoding($false)))

    & python $normalizer --input $inputPath --output $outputPath
    if ($LASTEXITCODE -ne 0) {
        throw "Normalizer exited with code $LASTEXITCODE"
    }

    $result = [System.IO.File]::ReadAllText($outputPath, (New-Object System.Text.UTF8Encoding($false)))
    $expected = "R ($tauOut) =e -${alphaOut}${tauOut} cos${omegaOut}${tauOut}; 2${piOut}"

    if ($result -ne $expected) {
        throw "Normalization output mismatch.`nExpected: $expected`nActual: $result"
    }

    Write-Output "PASS"
}
finally {
    if (Test-Path -LiteralPath $tempDir) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force
    }
}
