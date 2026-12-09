# Credit check - enforces the mandatory, non-removable developer credit.
#
#   pwsh -File tool\check-credit.ps1
#
# Exits 1 if the credit is missing anywhere it is required.
# Part of the legal (GPL-3.0 + NOTICE), build (CI) and runtime (UI/binary) layers.

param(
    [string]$Root = (Join-Path $PSScriptRoot '..')
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path $Root).Path
$failures = [System.Collections.Generic.List[string]]::new()

function Need {
    param([string]$RelPath, [string]$Pattern, [string]$Label)

    $path = Join-Path $root $RelPath
    if (-not (Test-Path $path)) {
        $failures.Add("missing file: $RelPath")
        return
    }
    $content = Get-Content $path -Raw
    if ($content -notmatch $Pattern) {
        $failures.Add("$RelPath no longer contains $Label")
    }
}

$CREDIT = 'Tanzir Ahmed'
$URL = 'https://github\.com/iamtanzir'
$SUPPORT = 'supportkori\.com/tanzirahmed'

# ── legal ────────────────────────────────────────────────────────────────────
Need 'LICENSE' 'GNU GENERAL PUBLIC LICENSE' 'the GPL-3.0 text'
Need 'NOTICE' "$CREDIT" 'the developer credit'
Need 'NOTICE' $URL 'the developer URL'
Need 'NOTICE' "$SUPPORT" 'the support link'
Need 'README.md' "$CREDIT" 'the developer credit'
Need 'CREDITS.json' '"developer"\s*:\s*"Tanzir Ahmed"' 'the developer entry'
Need 'CREDITS.json' '"license"\s*:\s*"GPL-3.0"' 'the license entry'

# ── runtime: UI ──────────────────────────────────────────────────────────────
Need 'samples/flutter-starter/lib/main.dart' "$CREDIT" 'the credit constant'
Need 'samples/flutter-starter/lib/main.dart' "$SUPPORT" 'the support URL'
Need 'samples/flutter-starter/test/widget_test.dart' "$CREDIT" 'the credit test'
Need 'desktop/www/index.html' "$CREDIT" 'the credit footer'
Need 'desktop/www/index.html' "$SUPPORT" 'the support link'
Need 'extension/popup.html' "$CREDIT" 'the extension credit footer'
Need 'extension/popup.html' "$SUPPORT" 'the extension support link'

# ── runtime: binary ──────────────────────────────────────────────────────────
Need 'libc_wrapper/c/sprt_wrapper.c' "$CREDIT" 'the embedded binary credit'

# ── agent skill ─────────────────────────────────────────────────────────────
Need 'skills/universal-dev/SKILL.md' "$CREDIT" 'the credit rule'

# ── result ──────────────────────────────────────────────────────────────────
if ($failures.Count -gt 0) {
    foreach ($failure in $failures) {
        Write-Host "CREDIT CHECK FAILED: $failure" -ForegroundColor Red
    }
    Write-Host ''
    Write-Host 'The credit "Developed by Tanzir Ahmed (https://github.com/iamtanzir)" is mandatory.' -ForegroundColor Red
    Write-Host 'See NOTICE and docs/CREDIT.md.' -ForegroundColor Red
    exit 1
}

Write-Host 'Credit check passed: Tanzir Ahmed credited in license, UI, binary and skill.' -ForegroundColor Green
