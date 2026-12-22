<#
.SYNOPSIS
  Verifies a client code repository is safe to share/push without leaking
  private agency files, secrets, auth state, or internal notes.

.DESCRIPTION
  Run this BEFORE pushing or handing over any client repository.
  Exits with code 0 when clean, code 1 when any blocker finding is detected.

  Checks:
  1. Forbidden private agency folders or files (agency-kit, client templates,
     setup-new-client.ps1, private agency doc names).
  2. Forbidden secret/state files (.env*, *.pem, *.key, storageState*.json,
     Playwright traces/auth dumps).
  3. High-signal secret prefixes inside text files (excluding .git and
     node_modules and ai-docs reference docs where key prefixes are named as examples).
  4. References to private agency markers (agency-kit, setup-new-client) in app code.

.PARAMETER Path
  Path to the client repository root.

.PARAMETER StrictDocs
  Also scan ai-docs/ for secret-like patterns (disabled by default only for
  known placeholder examples such as REPLACE_WITH_ or sb_publishable_...).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File ".\Test-ClientExport.ps1" -Path "C:\projects\acme-salon-web"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Path,

    [switch]$StrictDocs
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
    Write-Host "ERROR: Folder not found: $Path" -ForegroundColor Red
    exit 1
}

$targetFull = (Resolve-Path -LiteralPath $Path).Path.TrimEnd('\', '/')
$findings = New-Object System.Collections.Generic.List[string]

$allItems = Get-ChildItem -LiteralPath $targetFull -Recurse -Force |
    Where-Object {
        $relCheck = $_.FullName.Substring($targetFull.Length).TrimStart('\', '/')
        $relCheck -notmatch '^(\.git|node_modules|\.next|dist|build|\.angular)([\\/]|$)' -and
        $relCheck -notmatch '[\\/](\.git|node_modules|\.next|dist|build|\.angular)[\\/]'
    }

$forbiddenNames = @(
    'agency-kit',
    'setup-new-client.ps1',
    'CLIENT_PROFILE.md',
    'SCOPE_AND_QUOTE.md',
    'ACCESS_AND_ACCOUNTS.md',
    'CONTENT_TRACKER.md',
    'CHANGE_REQUESTS.md',
    'COMMUNICATION_LOG.md',
    'INVOICES_AND_MILESTONES.md',
    'ACCEPTANCE_SIGN_OFF.md',
    'APPLICABILITY_AND_LICENSE_REGISTER.md'
)

foreach ($item in $allItems) {
    $rel = $item.FullName.Substring($targetFull.Length).TrimStart('\', '/')
    $name = $item.Name

    # 1. Forbidden private agency folders / files
    foreach ($bad in $forbiddenNames) {
        if ($name -ieq $bad) {
            $findings.Add("PRIVATE-AGENCY: $rel")
        }
    }

    if ($item.PSIsContainer) { continue }

    # 2. Forbidden secret, key, or auth-state files
    $isEnvExample = ($name -ieq '.env.example' -or $name -ieq 'env.example')
    if (-not $isEnvExample -and $name -match '^\.env(\..+)?$') {
        $findings.Add("ENV-FILE: $rel (must not be committed or exported)")
    }
    if ($name -match '\.(pem|key|p12|pfx|jks|keystore)$') {
        $findings.Add("KEY-FILE: $rel")
    }
    if ($name -match 'storageState.*\.json$|auth-state.*\.json$' -or $rel -match '(^|[\\/])\.auth[\\/]') {
        $findings.Add("AUTH-STATE: $rel")
    }
    if ($rel -match 'playwright-report[\\/]|test-results[\\/].*\.zip$') {
        $findings.Add("TEST-TRACE: $rel (traces may contain session tokens or PII)")
    }

    # Skip large binaries for text scanning
    if ($item.Length -gt 2MB) { continue }
    $ext = $item.Extension.ToLowerInvariant()
    $binaryExts = @('.png','.jpg','.jpeg','.gif','.webp','.avif','.ico','.woff','.woff2','.ttf','.otf','.pdf','.zip','.gz','.mp4','.mp3','.wav','.exe','.dll','.so')
    if ($binaryExts -contains $ext) { continue }

    $inKitRefDocs = ($rel -match '^ai-docs[\\/](guides|blueprints|checklists|prompts|templates)[\\/]')
    $inAppCode = -not $inKitRefDocs

    $content = ''
    try {
        $content = [System.IO.File]::ReadAllText($item.FullName)
    } catch {
        continue
    }

    # 3. Private agency markers inside client repo files
    if ($content -match '(?i)agency-kit|setup-new-client\.ps1') {
        $findings.Add("AGENCY-REF: $rel mentions private agency-kit or setup-new-client.ps1")
    }

    # 4. High-signal secret patterns (never print the matched value!)
    if ($inAppCode -or $StrictDocs) {
        $secretPatterns = @(
            @{ Label = 'SECRET-SUPABASE'; Regex = 'sb_secret_[A-Za-z0-9_-]{16,}' },
            @{ Label = 'SECRET-OPENAI';   Regex = 'sk-(proj-)?[A-Za-z0-9_-]{20,}' },
            @{ Label = 'SECRET-AWS';      Regex = 'AKIA[0-9A-Z]{16}' },
            @{ Label = 'SECRET-GITHUB';   Regex = 'gh[pousr]_[A-Za-z0-9]{25,}' },
            @{ Label = 'SECRET-STRIPE';   Regex = 'sk_live_[A-Za-z0-9]{16,}' },
            @{ Label = 'SECRET-RAZORPAY'; Regex = 'rzp_live_[A-Za-z0-9]{10,}' },
            @{ Label = 'SECRET-PRIVKEY';  Regex = '-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----' }
        )
        foreach ($p in $secretPatterns) {
            if ($content -match $p.Regex) {
                $findings.Add("$($p.Label): $rel (value redacted)")
            }
        }
    }

    # 5. Flag leftover placeholder digests/SHAs in live GitHub Actions workflows
    if ($rel -match '^\.github[\\/]workflows[\\/].*\.ya?ml$') {
        if ($content -match 'REPLACE_WITH_REVIEWED_DIGEST') {
            $findings.Add("UNPINNED-DIGEST: $rel still contains REPLACE_WITH_REVIEWED_DIGEST")
        }
        if ($content -match '<FULL_COMMIT_SHA>') {
            $findings.Add("UNPINNED-SHA: $rel still contains <FULL_COMMIT_SHA>")
        }
    }
}

Write-Host "Scanned: $targetFull"
if ($findings.Count -gt 0) {
    Write-Host ""
    Write-Host "FAIL: $($findings.Count) issue(s) found:" -ForegroundColor Red
    foreach ($f in $findings) {
        Write-Host "  - $f" -ForegroundColor Red
    }
    exit 1
}

Write-Host "PASS: No private agency files, auth state, or secret patterns detected." -ForegroundColor Green
exit 0
