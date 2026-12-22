<#
.SYNOPSIS
  Creates a PRIVATE per-client agency folder outside the client's code repository.

.DESCRIPTION
  Copies the 9 blank client-management templates from "agency-kit\templates\client"
  into the destination folder (for example "C:\agency-clients\acme-salon").
  NEVER copies agency-kit files into a client Git repo and NEVER overwrites an
  existing file in the destination folder, even when run again.

.PARAMETER Destination
  The private folder for this client. Created if it does not exist.
  Paths with spaces are supported; put them in quotes.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File ".\setup-new-client.ps1" -Destination "C:\agency-clients\acme-salon"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Destination
)

$ErrorActionPreference = 'Stop'

$kitRoot = $PSScriptRoot
if ([string]::IsNullOrEmpty($kitRoot)) {
    $kitRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
}
$source = Join-Path $kitRoot 'agency-kit\templates\client'
$projectKitDir = Join-Path $kitRoot 'project-kit'

if (-not (Test-Path -LiteralPath $source -PathType Container)) {
    Write-Host "Cannot find 'agency-kit\templates\client' next to this script: $source" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path -LiteralPath $Destination)) {
    New-Item -ItemType Directory -Path $Destination -Force | Out-Null
    Write-Host "Created folder: $Destination"
}
if (-not (Test-Path -LiteralPath $Destination -PathType Container)) {
    Write-Host "Destination exists but is not a folder: $Destination" -ForegroundColor Red
    exit 1
}

$sourceFull = (Resolve-Path -LiteralPath $source).Path.TrimEnd('\', '/')
$destFull = (Resolve-Path -LiteralPath $Destination).Path.TrimEnd('\', '/')
$projectKitFull = (Resolve-Path -LiteralPath $projectKitDir).Path.TrimEnd('\', '/')

if ($destFull -eq $sourceFull -or $destFull.StartsWith($sourceFull + [System.IO.Path]::DirectorySeparatorChar)) {
    Write-Host "The destination must not be inside 'agency-kit\templates\client'." -ForegroundColor Red
    exit 1
}
if ($destFull -eq $projectKitFull -or $destFull.StartsWith($projectKitFull + [System.IO.Path]::DirectorySeparatorChar)) {
    Write-Host "Do not put private client docs inside 'project-kit'. Use a separate private folder." -ForegroundColor Red
    exit 1
}

$warnGit = Test-Path -LiteralPath (Join-Path $destFull '.git')
if ($warnGit) {
    Write-Host "WARNING: Destination looks like a Git repository. Keep private agency client notes OUTSIDE client repos!" -ForegroundColor Red
}

$created = 0
$kept = 0

$files = Get-ChildItem -LiteralPath $sourceFull -File -Filter '*.md'
foreach ($file in $files) {
    $target = Join-Path $destFull $file.Name
    if (Test-Path -LiteralPath $target) {
        Write-Host "  kept existing file: $($file.Name)" -ForegroundColor DarkYellow
        $kept++
    }
    else {
        Copy-Item -LiteralPath $file.FullName -Destination $target
        $created++
    }
}

Write-Host ""
Write-Host "Done." -ForegroundColor Green
Write-Host "  Private client docs created: $created"
Write-Host "  Existing files kept:         $kept"
Write-Host ""
Write-Host "Private client folder: $destFull"
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Fill in CLIENT_PROFILE.md and SCOPE_AND_QUOTE.md (NO passwords or real end-customer PII)."
Write-Host "  2. Keep the client's code and project-kit in a SEPARATE Git repository."
Write-Host "  3. Use agency-kit\guides\, message-templates.md and prompts\agency-prompts.md privately."
