# Universal Dev — browser extension build
#
# Produces one installable package per browser family in ..\dist\extension\
#
#   pwsh -File build.ps1
#
# Chrome / Edge / Brave / Opera / Vivaldi  → ud-chromium.zip   (MV3 service worker)
# Firefox                                  → ud-firefox.zip    (MV3 event page)
# Safari (macOS/iOS)                       → needs Xcode: see SAFARI.md

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$dist = Join-Path (Split-Path -Parent $root) 'dist\extension'

$files = @(
    'manifest.json',
    'popup.html',
    'popup.css',
    'popup.js',
    'background.js',
    'ud-api.js',
    'ai.js'
)
$dirs = @('icons', '_locales')

function Copy-Payload($target) {
    New-Item -ItemType Directory -Force -Path $target | Out-Null
    foreach ($f in $files) {
        Copy-Item (Join-Path $root $f) (Join-Path $target $f) -Force
    }
    foreach ($d in $dirs) {
        Copy-Item (Join-Path $root $d) (Join-Path $target $d) -Recurse -Force
    }
}

function New-Zip($source, $zipPath) {
    if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
    Compress-Archive -Path (Join-Path $source '*') -DestinationPath $zipPath -CompressionLevel Optimal
    $kb = [math]::Round((Get-Item $zipPath).Length / 1KB, 1)
    Write-Host ("  -> {0}  ({1} KB)" -f (Split-Path -Leaf $zipPath), $kb) -ForegroundColor Green
}

# ── Chromium family ───────────────────────────────────────────────────────────
Write-Host "`n[1/2] Chromium (Chrome, Edge, Brave, Opera, Vivaldi)" -ForegroundColor Cyan
$chromium = Join-Path $dist 'chromium'
if (Test-Path $chromium) { Remove-Item $chromium -Recurse -Force }
Copy-Payload $chromium
New-Zip $chromium (Join-Path $dist 'ud-chromium.zip')

# ── Firefox ───────────────────────────────────────────────────────────────────
Write-Host "`n[2/2] Firefox" -ForegroundColor Cyan
$firefox = Join-Path $dist 'firefox'
if (Test-Path $firefox) { Remove-Item $firefox -Recurse -Force }
Copy-Payload $firefox

# Firefox does not run MV3 service workers as `service_worker`; it uses an event page.
$manifestPath = Join-Path $firefox 'manifest.json'
$manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json
$manifest.PSObject.Properties.Remove('background')
$manifest | Add-Member -NotePropertyName 'background' -NotePropertyValue ([pscustomobject]@{
    scripts = @('ud-api.js', 'background.js')
}) -Force
$manifest | Add-Member -NotePropertyName 'browser_specific_settings' -NotePropertyValue ([pscustomobject]@{
    gecko = [pscustomobject]@{
        id            = 'universal-dev@iamtanzir.github.io'
        strict_min_version = '115.0'
    }
}) -Force
$manifest | ConvertTo-Json -Depth 20 | Set-Content $manifestPath -Encoding UTF8
New-Zip $firefox (Join-Path $dist 'ud-firefox.zip')

Write-Host "`nDone. Packages in: $dist" -ForegroundColor Yellow
Write-Host "Safari: xcrun safari-web-extension-converter $chromium   (macOS + Xcode লাগবে)" -ForegroundColor DarkGray
