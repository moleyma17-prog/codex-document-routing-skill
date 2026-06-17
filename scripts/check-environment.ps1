[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$markitdownPath = "C:\Users\mrm31\Miniconda3\Scripts\markitdown.exe"
$profilePath = "C:\Users\mrm31\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1"

function Test-CommandExists {
    param([string]$CommandName)

    $command = Get-Command $CommandName -ErrorAction SilentlyContinue
    return $null -ne $command
}

function Write-CheckResult {
    param(
        [string]$Name,
        [bool]$Passed,
        [string]$Level,
        [string]$Details,
        [string]$NextAction
    )

    $status = if ($Passed) { "OK" } else { "MISSING" }
    Write-Output ("[{0}] {1} ({2})" -f $status, $Name, $Level)
    Write-Output ("  Details: " + $Details)
    Write-Output ("  Next: " + $NextAction)
}

$results = @()

$results += [pscustomobject]@{
    Name = "git"
    Passed = (Test-CommandExists -CommandName "git")
    Level = "required"
    Details = "Needed for version control and GitHub publishing."
    NextAction = "Install Git for Windows if missing."
}

$results += [pscustomobject]@{
    Name = "python"
    Passed = (Test-CommandExists -CommandName "python")
    Level = "required"
    Details = "Needed for helper scripts and plugin validation."
    NextAction = "Install Python 3 if missing."
}

$results += [pscustomobject]@{
    Name = "markitdown"
    Passed = (Test-Path -LiteralPath $markitdownPath)
    Level = "optional-fallback"
    Details = "Used only when native handling is not enough or Markdown conversion is explicitly needed."
    NextAction = "Install MarkItDown or update the path in this script if you want fallback conversion."
}

$results += [pscustomobject]@{
    Name = "gh"
    Passed = (Test-CommandExists -CommandName "gh")
    Level = "optional"
    Details = "GitHub CLI is convenient but not required for publishing."
    NextAction = "Install with `winget install --id GitHub.cli` if you want a simpler GitHub workflow."
}

$results += [pscustomobject]@{
    Name = "powershell-profile"
    Passed = (Test-Path -LiteralPath $profilePath)
    Level = "optional"
    Details = "Useful when you want persistent PowerShell command aliases or wrappers."
    NextAction = "Create the profile file only if you need custom shell behavior."
}

$results += [pscustomobject]@{
    Name = "openai-api-key"
    Passed = [bool]$env:OPENAI_API_KEY
    Level = "optional-ocr"
    Details = "Needed only if you want OCR mode with an OpenAI-backed vision route."
    NextAction = "Set OPENAI_API_KEY if you plan to use OCR mode."
}

$results += [pscustomobject]@{
    Name = "azure-cu-endpoint"
    Passed = [bool]$env:AZURE_CONTENT_UNDERSTANDING_ENDPOINT
    Level = "optional-azure"
    Details = "Needed only if you want Azure Content Understanding."
    NextAction = "Set AZURE_CONTENT_UNDERSTANDING_ENDPOINT if you plan to use Azure CU."
}

Write-Output "Codex Document Routing Skill Environment Check"
Write-Output "---------------------------------------------"

foreach ($result in $results) {
    Write-CheckResult -Name $result.Name -Passed $result.Passed -Level $result.Level -Details $result.Details -NextAction $result.NextAction
}

$requiredFailures = @($results | Where-Object { $_.Level -eq "required" -and -not $_.Passed })
if ($requiredFailures.Count -gt 0) {
    Write-Output ""
    Write-Output "Overall: setup is incomplete because one or more required tools are missing."
    exit 1
}

Write-Output ""
Write-Output "Overall: required tools are present. Optional tools can be added later if you need fallback or publishing conveniences."
