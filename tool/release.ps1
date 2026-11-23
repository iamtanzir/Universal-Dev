# Universal Dev — release packaging
#
# সব ইনস্টলেবল + সোর্স একসাথে dist\ এ জড়ো করে, তারপর একটা master zip বানায়।
#
#   pwsh -File tool\release.ps1
#
# dist\layout:
#   UniversalDev-android.apk
#   UniversalDev-android.aab
#   UniversalDev-windows-x64.zip
#   UniversalDev-web.zip
#   UniversalDev-linux-x64.tar.gz      (CI-তে তৈরি হয়)
#   UniversalDev-macos.dmg             (CI-তে তৈরি হয়)
#   UniversalDev-ios.ipa               (CI-তে তৈরি হয়)
#   extension\ud-chromium.zip
#   extension\ud-firefox.zip
#   UniversalDev-source.zip
#   UniversalDev-all-platforms.zip     ← সব একসাথে

param(
    [switch]$SkipBuild
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$app = Join-Path $root 'app'
$dist = Join-Path $root 'dist'

# pwsh (PowerShell 7) থাকলে সেটাই, নাহলে Windows PowerShell 5.1
$PS = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell.exe' }

function Step($m) { Write-Host "`n=== $m ===" -ForegroundColor Cyan }
function Ok($m) { Write-Host "  OK  $m" -ForegroundColor Green }
function Warn($m) { Write-Host "  !!  $m" -ForegroundColor Yellow }

if (-not $SkipBuild) {
    Step 'Build'
    & $PS -NoProfile -File (Join-Path $root 'tool\build.ps1') -Target all
}

New-Item -ItemType Directory -Force -Path $dist | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $dist 'extension') | Out-Null

function Copy-Artifact($source, $name) {
    if (Test-Path $source) {
        Copy-Item $source (Join-Path $dist $name) -Force
        $kb = [math]::Round((Get-Item (Join-Path $dist $name)).Length / 1KB, 1)
        Ok ("{0}  ({1} KB)" -f $name, $kb)
    } else {
        Warn "পাওয়া যায়নি: $source"
    }
}

Step 'Collect artifacts'

Copy-Artifact (Join-Path $app 'build\app\outputs\flutter-apk\app-release.apk') 'UniversalDev-android.apk'
Copy-Artifact (Join-Path $app 'build\app\outputs\bundle\release\app-release.aab') 'UniversalDev-android.aab'

# Windows: zip the whole Release folder — the .exe needs its DLLs alongside.
$winRelease = Join-Path $app 'build\windows\x64\runner\Release'
if (-not (Test-Path $winRelease)) {
    $winRelease = Join-Path $app 'build\windows\runner\Release'
}
if (Test-Path $winRelease) {
    $zip = Join-Path $dist 'UniversalDev-windows-x64.zip'
    if (Test-Path $zip) { Remove-Item $zip -Force }
    Compress-Archive -Path (Join-Path $winRelease '*') -DestinationPath $zip -CompressionLevel Optimal
    Ok ("UniversalDev-windows-x64.zip  ({0:N1} MB)" -f ((Get-Item $zip).Length / 1MB))
} else {
    Warn 'Windows release folder নেই'
}

# Web: zip the build output.
$web = Join-Path $app 'build\web'
if (Test-Path $web) {
    $zip = Join-Path $dist 'UniversalDev-web.zip'
    if (Test-Path $zip) { Remove-Item $zip -Force }
    Compress-Archive -Path (Join-Path $web '*') -DestinationPath $zip -CompressionLevel Optimal
    Ok ("UniversalDev-web.zip  ({0:N1} MB)" -f ((Get-Item $zip).Length / 1MB))
} else {
    Warn 'Web build নেই'
}

# Extension packages already land in dist\extension via extension\build.ps1
foreach ($ext in @('ud-chromium.zip', 'ud-firefox.zip')) {
    $p = Join-Path $dist "extension\$ext"
    if (Test-Path $p) { Ok "extension\$ext" } else { Warn "extension\$ext নেই" }
}

# Anything the CI produced (ipa / dmg / linux) copied into the repo root gets picked up.
foreach ($f in @('UniversalDev-ios.ipa', 'UniversalDev-ios-unsigned.ipa',
                 'UniversalDev-macos.dmg', 'UniversalDev-linux-x64.tar.gz')) {
    $p = Join-Path $root $f
    if (Test-Path $p) { Copy-Artifact $p $f }
}

# ── Source zip (clean code, no build output) ─────────────────────────────────
Step 'Source zip'
$sourceZip = Join-Path $dist 'UniversalDev-source.zip'
if (Test-Path $sourceZip) { Remove-Item $sourceZip -Force }

$staging = Join-Path $env:TEMP ("ud_src_" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $staging | Out-Null

$exclude = @('.dart_tool', 'build', 'dist', '.git', 'node_modules', '.idea',
             'ephemeral', 'Pods', '.gradle')

$robocopyArgs = @($root, (Join-Path $staging 'Universal-Dev'), '/E', '/NFL', '/NDL', '/NJH', '/NJS', '/NP')
foreach ($x in $exclude) { $robocopyArgs += @('/XD', $x) }
& robocopy @robocopyArgs | Out-Null
if ($LASTEXITCODE -ge 8) { throw "robocopy failed ($LASTEXITCODE)" }

Compress-Archive -Path (Join-Path $staging '*') -DestinationPath $sourceZip -CompressionLevel Optimal
Remove-Item $staging -Recurse -Force
Ok ("UniversalDev-source.zip  ({0:N1} MB)" -f ((Get-Item $sourceZip).Length / 1MB))

# ── Master zip ───────────────────────────────────────────────────────────────
Step 'Master zip'
$master = Join-Path $dist 'UniversalDev-all-platforms.zip'
if (Test-Path $master) { Remove-Item $master -Force }

$items = Get-ChildItem $dist -Exclude 'UniversalDev-all-platforms.zip'
Compress-Archive -Path $items.FullName -DestinationPath $master -CompressionLevel Optimal
Ok ("UniversalDev-all-platforms.zip  ({0:N1} MB)" -f ((Get-Item $master).Length / 1MB))

Write-Host "`nসব ফাইল: $dist" -ForegroundColor Cyan
Get-ChildItem $dist -Recurse -File |
    Sort-Object Length -Descending |
    Select-Object @{n = 'File'; e = { $_.FullName.Replace("$dist\", '') } },
                  @{n = 'MB'; e = { [math]::Round($_.Length / 1MB, 2) } } |
    Format-Table -AutoSize
