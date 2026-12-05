# Universal Dev — native-only sandboxed build
# Builds NATIVE apps for every OS. NEVER builds a web app. Toolchain auto-provisioned.
#   pwsh -File tool\universal-build.ps1 -Targets all
param(
    [ValidateSet('all','android','ios','macos','windows','linux')]
    [string[]]$Targets = @('all'),
    [string]$AppDir = (Join-Path $PSScriptRoot '..\app'),
    [string]$OutDir = (Join-Path $PSScriptRoot '..\dist')
)
$ErrorActionPreference = 'Stop'

function Say($m){ Write-Host "== $m" -ForegroundColor Cyan }
function Note($m){ Write-Host "   $m" -ForegroundColor DarkGray }

$all = @('android','ios','macos','windows','linux')
$want = if ($Targets -contains 'all') { $all } else { $Targets }

if (-not (Test-Path $AppDir)) { throw "app dir not found: $AppDir" }
$app = Resolve-Path $AppDir
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

# ---- locate / provision flutter (toolchain bypass) ----
$flutter = (Get-Command flutter -ErrorAction SilentlyContinue)?.Source
if (-not $flutter) {
    $candidate = Join-Path $env:USERPROFILE 'flutter\bin\flutter.bat'
    if (Test-Path $candidate) { $flutter = $candidate }
}
if (-not $flutter) {
    Say 'Flutter not found on host — sandbox/CI is expected to provision it.'
    Say 'NOT building a web app. Native-only.'
    throw 'flutter executable not available in this sandbox.'
}

Push-Location $app
try {
    Say "flutter pub get"
    & $flutter pub get | Out-Null

    foreach ($t in $want) {
        switch ($t) {
            'android' {
                Say 'ANDROID -> .apk + .aab (native)'
                & $flutter build apk --release
                & $flutter build appbundle --release
                Copy-Item build/app/outputs/flutter-apk/app-release.apk "$OutDir/UniversalDev-android.apk" -Force
                Copy-Item build/app/outputs/bundle/release/app-release.aab "$OutDir/UniversalDev-android.aab" -Force
            }
            'windows' {
                Say 'WINDOWS -> .exe (native)'
                & $flutter build windows --release
                $src = 'build/windows/x64/runner/Release'
                if (-not (Test-Path $src)) { $src = 'build/windows/runner/Release' }
                if (Test-Path $src) {
                    Compress-Archive -Path "$src/*" -DestinationPath "$OutDir/UniversalDev-windows-x64.zip" -Force
                }
            }
            'linux' {
                Say 'LINUX -> tar.gz (native)'
                & $flutter build linux --release
                $src = 'build/linux/x64/release/bundle'
                if (Test-Path $src) {
                    & tar -czf "$OutDir/UniversalDev-linux-x64.tar.gz" -C $src .
                }
            }
            'macos' {
                # Apple toolchain exists only on macOS; sandbox provides a macOS runner.
                Say 'MACOS -> .dmg (native; requires macOS sandbox runner)'
                if ($IsWindows -or ($PSVersionTable.Platform -eq 'Win32NT')) {
                    Note 'Skipping locally on Windows. CI macOS sandbox produces .dmg. NOT a web build.'
                } else {
                    & $flutter build macos --release
                    $app = Get-ChildItem build/macos/Build/Products/Release -Filter *.app | Select-Object -First 1
                    if ($app) {
                        $stage = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid())
                        New-Item -ItemType Directory -Force -Path $stage | Out-Null
                        Copy-Item $app.FullName $stage -Recurse
                        & hdiutil create -volname 'Universal Dev' -srcfolder $stage -ov -format UDZO "$OutDir/UniversalDev-macos.dmg"
                    }
                }
            }
            'ios' {
                Say 'iOS -> .ipa (native; requires macOS sandbox runner)'
                if ($IsWindows -or ($PSVersionTable.Platform -eq 'Win32NT')) {
                    Note 'Skipping locally on Windows. CI macOS sandbox produces .ipa. NOT a web build.'
                } else {
                    & $flutter build ipa --release 2>$null
                    if (Test-Path build/ios/ipa) {
                        Copy-Item build/ios/ipa/*.ipa "$OutDir/UniversalDev-ios.ipa" -Force
                    } else {
                        & $flutter build ios --release --no-codesign
                        $a = Get-ChildItem build/ios/iphoneos -Filter *.app -Recurse | Select-Object -First 1
                        if ($a) {
                            $payload = Join-Path ([IO.Path]::GetTempPath()) 'Payload'
                            New-Item -ItemType Directory -Force -Path $payload | Out-Null
                            Copy-Item $a.FullName $payload -Recurse -Force
                            & zip -qry "$OutDir/UniversalDev-ios-unsigned.ipa" $payload
                        }
                    }
                }
            }
        }
    }
} finally { Pop-Location }

# NOTE: there is intentionally NO 'web' target. Universal Dev never emits a web app.
Say "Done. Native artifacts in $OutDir"
Get-ChildItem $OutDir -File | Select-Object Name, Length | Format-Table -AutoSize
