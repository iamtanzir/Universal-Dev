# Universal Dev — local build
#
#   pwsh -File tool\build.ps1                 # এই মেশিনে সম্ভব সব
#   pwsh -File tool\build.ps1 -Target apk
#   pwsh -File tool\build.ps1 -Target exe
#   pwsh -File tool\build.ps1 -Target web
#   pwsh -File tool\build.ps1 -Target extension
#
# .ipa আর .dmg শুধু macOS-এ তৈরি হয় — .github/workflows/build.yml দেখো।

param(
    [ValidateSet('all', 'apk', 'aab', 'exe', 'web', 'extension')]
    [string]$Target = 'all'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$app = Join-Path $root 'app'

# pwsh (PowerShell 7) থাকলে সেটাই, নাহলে Windows PowerShell 5.1
$PS = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell.exe' }

function Step($m) { Write-Host "`n=== $m ===" -ForegroundColor Cyan }
function Ok($m) { Write-Host "  OK  $m" -ForegroundColor Green }
function Warn($m) { Write-Host "  !!  $m" -ForegroundColor Yellow }

$flutter = Get-Command flutter -ErrorAction SilentlyContinue
if (-not $flutter) {
    Warn "flutter PATH-এ নেই। চালাও:  `$env:Path = 'C:\Users\User\flutter\bin;' + `$env:Path"
    exit 1
}

Push-Location $app
try {
    Step "flutter pub get"
    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'pub get failed' }

    if ($Target -in @('all', 'apk', 'aab')) {
        $sdk = $env:ANDROID_HOME
        if (-not $sdk) { $sdk = $env:ANDROID_SDK_ROOT }
        if (-not $sdk) { $sdk = "$env:LOCALAPPDATA\Android\Sdk" }

        if (Test-Path $sdk) {
            if (-not $env:ANDROID_HOME) { $env:ANDROID_HOME = $sdk }
            Step "Android  (SDK: $sdk)"

            if ($Target -in @('all', 'apk')) {
                flutter build apk --release
                if ($LASTEXITCODE -ne 0) { throw 'APK build failed' }
                Ok 'build\app\outputs\flutter-apk\app-release.apk'
            }
            if ($Target -in @('all', 'aab')) {
                flutter build appbundle --release
                if ($LASTEXITCODE -ne 0) { throw 'AAB build failed' }
                Ok 'build\app\outputs\bundle\release\app-release.aab'
            }
        } else {
            Warn "Android SDK নেই ($sdk)"
        }
    }

    if ($Target -in @('all', 'exe')) {
        Step 'Windows desktop'
        $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
        $hasMsvc = $false
        if (Test-Path $vswhere) {
            $hasMsvc = [bool](& $vswhere -latest -products * `
                -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 `
                -property installationPath)
        }

        if ($hasMsvc) {
            flutter build windows --release
            if ($LASTEXITCODE -ne 0) { throw 'Windows build failed' }
            Ok 'build\windows\x64\runner\Release\'
        } else {
            Warn 'MSVC Build Tools নেই — .exe বানানো যাবে না।'
            Warn 'Admin PowerShell-এ: winget install Microsoft.VisualStudio.2022.BuildTools --override "--add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"'
        }
    }

    if ($Target -in @('all', 'web')) {
        Step 'Web (PWA)'
        flutter build web --release --pwa-strategy offline-first
        if ($LASTEXITCODE -ne 0) { throw 'Web build failed' }
        Ok 'build\web\'
    }
}
finally {
    Pop-Location
}

if ($Target -in @('all', 'extension')) {
    Step 'Browser extension'
    & $PS -NoProfile -File (Join-Path $root 'extension\build.ps1')
}

if ($Target -eq 'all') {
    Step 'iOS / macOS'
    Warn '.ipa আর .dmg শুধু macOS-এ তৈরি হয়।'
    Warn 'GitHub Actions: .github/workflows/build.yml — push করলেই artifact পাবে।'
}

Write-Host "`nসম্পন্ন।" -ForegroundColor Cyan
