<#
.SYNOPSIS
  Copies the AI project kit into a new or existing project folder.

.DESCRIPTION
  1. Copies everything inside "project-kit" (AGENTS.md, CLAUDE.md, .claude, .github, ai-docs)
     into the destination folder.
  2. Creates "ai-docs\project" in the destination and copies the blank project documents
     (PROJECT_BRIEF.md, SPEC.md, ARCHITECTURE.md, ...) into it.

  Files that already exist in the destination are skipped, never overwritten,
  unless -Force is given. Project documents in "ai-docs\project" are never overwritten,
  even with -Force, so your project's own work cannot be lost.

.PARAMETER Destination
  The project folder. It is created when it does not exist. Paths with spaces are fine;
  put them in quotes.

.PARAMETER Force
  Overwrite existing kit files (guides, checklists, AGENTS.md, ...) with the versions
  from this kit. Use it to update a project to a newer kit. Note: this also replaces
  the project's AGENTS.md, so save its "Project commands" and "Lessons learned" first.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File ".\setup-new-project.ps1" -Destination "C:\projects\my-new-site"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Destination,

    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$kitRoot = $PSScriptRoot
if ([string]::IsNullOrEmpty($kitRoot)) {
    $kitRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
}
$source = Join-Path $kitRoot 'project-kit'

if (-not (Test-Path -LiteralPath $source -PathType Container)) {
    Write-Host "Cannot find the 'project-kit' folder next to this script: $source" -ForegroundColor Red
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

if ($destFull -eq $sourceFull -or $destFull.StartsWith($sourceFull + [System.IO.Path]::DirectorySeparatorChar)) {
    Write-Host "The destination must not be the kit's own 'project-kit' folder." -ForegroundColor Red
    exit 1
}

$copied = 0
$skipped = 0
$overwritten = 0

# 1. Copy the kit files.
$files = Get-ChildItem -LiteralPath $sourceFull -Recurse -File -Force
foreach ($file in $files) {
    $relative = $file.FullName.Substring($sourceFull.Length).TrimStart('\', '/')
    $target = Join-Path $destFull $relative
    $targetDir = Split-Path -Parent $target

    if (-not (Test-Path -LiteralPath $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    }

    $isProjectDoc = $relative -like 'ai-docs\project\*' -or $relative -like 'ai-docs/project/*'

    if (Test-Path -LiteralPath $target) {
        if ($Force -and -not $isProjectDoc) {
            Copy-Item -LiteralPath $file.FullName -Destination $target -Force
            $overwritten++
        }
        else {
            Write-Host "  skipped (already exists): $relative" -ForegroundColor DarkYellow
            $skipped++
        }
    }
    else {
        Copy-Item -LiteralPath $file.FullName -Destination $target
        $copied++
    }
}

# 2. Create the project documents from the templates (never overwrite).
$templates = Join-Path $destFull 'ai-docs\templates'
$projectDir = Join-Path $destFull 'ai-docs\project'
if (-not (Test-Path -LiteralPath $projectDir)) {
    New-Item -ItemType Directory -Path $projectDir -Force | Out-Null
}

$created = 0
if (Test-Path -LiteralPath $templates -PathType Container) {
    $docs = Get-ChildItem -LiteralPath $templates -File -Filter '*.md'
    foreach ($doc in $docs) {
        $target = Join-Path $projectDir $doc.Name
        if (Test-Path -LiteralPath $target) {
            Write-Host "  kept your existing project document: ai-docs\project\$($doc.Name)" -ForegroundColor DarkYellow
        }
        else {
            Copy-Item -LiteralPath $doc.FullName -Destination $target
            $created++
        }
    }
}

Write-Host ""
Write-Host "Done." -ForegroundColor Green
Write-Host "  Kit files copied:          $copied"
Write-Host "  Kit files overwritten:     $overwritten"
Write-Host "  Skipped (already existed): $skipped"
Write-Host "  Project documents created: $created (in ai-docs\project)"
Write-Host ""
Write-Host "Project folder: $destFull"
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Open the project folder in your AI coding tool."
Write-Host "  2. Paste this prompt and add a few sentences about what you want to build:"
Write-Host ""
Write-Host "       This is a full-stack project, from scratch to deployment and making it live." -ForegroundColor Cyan
Write-Host "       Read AGENTS.md, then ai-docs/PLAYBOOK.md, and start at Phase 0." -ForegroundColor Cyan
Write-Host ""
Write-Host "  3. More prompts: ai-docs\prompts\prompt-library.md"
if ($skipped -gt 0) {
    Write-Host ""
    Write-Host "Some files already existed and were left untouched. If the project already had an" -ForegroundColor DarkYellow
    Write-Host "AGENTS.md or CLAUDE.md, merge the kit's version into it by hand." -ForegroundColor DarkYellow
}
