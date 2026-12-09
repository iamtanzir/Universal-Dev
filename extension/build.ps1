# Universal Dev - browser extension build
#
# Produces one package per browser family in ..\dist\extension\:
#   ud-chromium.zip   Chrome, Edge, Brave, Opera, Vivaldi, Arc, ...
#   ud-firefox.zip    Firefox (adds gecko id for signing)
#   safari/           source for the Xcode converter (Safari needs macOS)
#
#   pwsh -File extension\build.ps1

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$dist = Join-Path (Split-Path -Parent $root) 'dist\extension'

$files = @('popup.html', 'popup.css', 'popup.js', 'manifest.json')
$dirs = @('icons')

function Copy-Payload([string]$target) {
    New-Item -ItemType Directory -Force -Path $target | Out-Null
    foreach ($f in $files) { Copy-Item (Join-Path $root $f) (Join-Path $target $f) -Force }
    foreach ($d in $dirs) {
        if (Test-Path (Join-Path $root $d)) {
            Copy-Item (Join-Path $root $d) (Join-Path $target $d) -Recurse -Force
        }
    }
}

function New-Zip([string]$source, [string]$zipPath) {
    if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
    Compress-Archive -Path (Join-Path $source '*') -DestinationPath $zipPath -CompressionLevel Optimal
    $kb = [math]::Round((Get-Item $zipPath).Length / 1KB, 1)
    Write-Host ("  -> {0}  ({1} KB)" -f (Split-Path -Leaf $zipPath), $kb) -ForegroundColor Green
}

# ── Chromium family ──────────────────────────────────────────────────────────
Write-Host "`n[1/3] Chromium (Chrome, Edge, Brave, Opera, Vivaldi, Arc)" -ForegroundColor Cyan
$chromium = Join-Path $dist 'chromium'
if (Test-Path $chromium) { Remove-Item $chromium -Recurse -Force }
Copy-Payload $chromium
New-Zip $chromium (Join-Path $dist 'ud-chromium.zip')

# ── Firefox ─────────────────────────────────────────────────────────────────
Write-Host "`n[2/3] Firefox" -ForegroundColor Cyan
$firefox = Join-Path $dist 'firefox'
if (Test-Path $firefox) { Remove-Item $firefox -Recurse -Force }
Copy-Payload $firefox

$manifestPath = Join-Path $firefox 'manifest.json'
$manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json
$manifest | Add-Member -NotePropertyName 'browser_specific_settings' -NotePropertyValue ([pscustomobject]@{
    gecko = [pscustomobject]@{
        id                 = 'universal-dev@iamtanzir.github.io'
        strict_min_version = '115.0'
    }
}) -Force
$manifest | ConvertTo-Json -Depth 20 | Set-Content $manifestPath -Encoding UTF8
New-Zip $firefox (Join-Path $dist 'ud-firefox.zip')

# ── Safari (source only) ────────────────────────────────────────────────────
Write-Host "`n[3/3] Safari (source for the Xcode converter)" -ForegroundColor Cyan
$safari = Join-Path $dist 'safari'
if (Test-Path $safari) { Remove-Item $safari -Recurse -Force }
Copy-Payload $safari
Write-Host "  -> safari/  (convert on macOS: xcrun safari-web-extension-converter safari)" -ForegroundColor Green

Write-Host "`nDone. Packages in: $dist" -ForegroundColor Yellow
Get-ChildItem $dist -File | Select-Object Name, @{n = 'KB'; e = { [math]::Round($_.Length / 1KB, 1) } } | Format-Table -AutoSize
