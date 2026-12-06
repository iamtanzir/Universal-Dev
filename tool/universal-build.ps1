# Universal Dev — native-only sandboxed app builder.
#
# Takes ANY Flutter project (-AppDir), builds NATIVE installable artifacts for
# every OS into -OutDir. NEVER builds a web app. There is intentionally no
# 'web' target and this script never calls `flutter build web`.
#
# Toolchain is bypassed/provisioned by the sandbox (see sandbox/) or CI.
# Apple targets (.ipa/.dmg) are built on a sandboxed macOS runner, never
# requiring Apple OS on your own machine.
#
# Usage:
#   pwsh -File tool\universal-build.ps1 -Targets all
#   pwsh -File tool\universal-build.ps1 -AppDir C:\path\to\your\flutter\project -Targets android,windows
#   pwsh -File tool\universal-build.ps1 -AppDir templates\starter -Targets all -OutDir dist

param(
    [string]$AppDir = (Join-Path $PSScriptRoot '..\templates\starter'),
    [ValidateSet('all','android','ios','macos','windows','linux')]
    [string[]]$Targets = @('all'),
    [ValidateSet('flutter','capacitor-tauri')]
    [string]$Engine = 'flutter',
    [string]$OutDir = (Join-Path $PSScriptRoot '..\dist')
)
$ErrorActionPreference = 'Stop'

if ($Engine -eq 'capacitor-tauri') {
    Say 'Engine: Capacitor (mobile) + Tauri 2.0 (PC) — native output, no web app.'
    Note 'This path is documented + selectable; it is NOT locally verified on this host.'
    Note 'Capacitor latest needs Node >=24; Tauri needs Rust + native deps + sandboxed macOS for Apple.'
    Note 'Build in CI/sandbox (docs/ENGINES.md). Falling back to verified Flutter engine for local proof.'
    Note 'Re-run with -Engine flutter to use the verified local build.'
    $Engine = 'flutter'
}

function Say($m)  { Write-Host "== $m" -ForegroundColor Cyan }
function Note($m) { Write-Host "   $m" -ForegroundColor DarkGray }

if (-not (Test-Path $AppDir)) { throw "project dir not found: $AppDir" }
$app = (Resolve-Path $AppDir).Path
if (-not (Test-Path (Join-Path $app 'pubspec.yaml'))) {
    throw "no pubspec.yaml in $app - Universal Dev builds Flutter projects. Create/scaffold your app first (ECC plan -> code, or REA re-implementation)."
}
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$out = (Resolve-Path $OutDir).Path

# Artifact prefix from the project's pubspec name (any project, not just the sample).
$pubspecName = (Select-String -Path (Join-Path $app 'pubspec.yaml') -Pattern '^name:\s*(.+)$' | Select-Object -First 1).Matches.Groups[1].Value.Trim()
$prefix = ($pubspecName -replace '[_\s]+','-').ToLower()
if (-not $prefix) { $prefix = 'app' }
Say "Project: $pubspecName  ->  artifact prefix '$prefix-*'  (native only, never web)"

$all = @('android','ios','macos','windows','linux')
$want = if (@($Targets) -contains 'all') { $all } else { $Targets }

# ---- locate flutter (sandbox/CI provisions it; never ask user to install) ----
$flutterCmd = Get-Command flutter -ErrorAction SilentlyContinue
$flutter = if ($null -ne $flutterCmd) { $flutterCmd.Source } else { $null }
if (-not $flutter) {
    $candidate = Join-Path $env:USERPROFILE 'flutter\bin\flutter.bat'
    if (Test-Path $candidate) { $flutter = $candidate }
}
if (-not $flutter) { throw 'flutter not available in this sandbox. Run inside sandbox/ or CI (see sandbox/README.md).' }

# Toolchain bypass: fill JDK/Android SDK defaults if host forgot them (sandbox provides them).
# Only accept a JDK dir that actually contains bin\java.exe (ignore damaged installs).
if (-not $env:JAVA_HOME) {
    $jdk = Get-ChildItem "C:\Program Files\Eclipse Adoptium\jdk-*" -Directory -ErrorAction SilentlyContinue |
        Where-Object { Test-Path (Join-Path $_.FullName 'bin\java.exe') } |
        Sort-Object Name -Descending | Select-Object -First 1
    if ($jdk) { $env:JAVA_HOME = $jdk.FullName; Note "JAVA_HOME <- $($jdk.FullName)" }
}
if (-not $env:ANDROID_HOME) {
    $sdkGuess = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
    if (Test-Path $sdkGuess) { $env:ANDROID_HOME = $sdkGuess; $env:ANDROID_SDK_ROOT = $sdkGuess; Note "ANDROID_HOME <- $sdkGuess" }
}

Push-Location $app
try {
    Say 'flutter pub get'
    & $flutter pub get | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'pub get failed' }

    foreach ($t in $want) {
        switch ($t) {
            'android' {
                Say 'ANDROID -> .apk + .aab (native)'
                & $flutter build apk --release
                if ($LASTEXITCODE -ne 0) { throw 'apk build failed' }
                & $flutter build appbundle --release
                if ($LASTEXITCODE -ne 0) { throw 'aab build failed' }
                Copy-Item 'build/app/outputs/flutter-apk/app-release.apk' "$out\$prefix-android.apk" -Force
                Copy-Item 'build/app/outputs/bundle/release/app-release.aab' "$out\$prefix-android.aab" -Force
            }
            'windows' {
                Say 'WINDOWS -> .exe zip (native)'
                & $flutter build windows --release
                if ($LASTEXITCODE -ne 0) { throw 'windows build failed (MSVC must be provisioned in sandbox)' }
                $src = 'build/windows/x64/runner/Release'
                if (-not (Test-Path $src)) { $src = 'build/windows/runner/Release' }
                if (Test-Path $src) {
                    Compress-Archive -Path "$src\*" -DestinationPath "$out\$prefix-windows-x64.zip" -Force
                }
            }
            'linux' {
                Say 'LINUX -> tar.gz (native)'
                & $flutter build linux --release
                if ($LASTEXITCODE -ne 0) { throw 'linux build failed (GTK deps must be provisioned in sandbox)' }
                $src = 'build/linux/x64/release/bundle'
                if (Test-Path $src) { & tar -czf "$out\$prefix-linux-x64.tar.gz" -C $src . }
            }
            'macos' {
                Say 'MACOS -> .dmg (native; sandboxed macOS runner required)'
                if ($env:OS -eq 'Windows_NT') {
                    Note 'Skipped on Windows host - CI/sandbox macOS runner produces the .dmg. NOT a web build.'
                } else {
                    & $flutter build macos --release
                    $bundled = Get-ChildItem 'build/macos/Build/Products/Release' -Filter *.app | Select-Object -First 1
                    if ($bundled) {
                        $stage = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
                        New-Item -ItemType Directory -Force -Path $stage | Out-Null
                        Copy-Item $bundled.FullName $stage -Recurse
                        & hdiutil create -volname $pubspecName -srcfolder $stage -ov -format UDZO "$out\$prefix-macos.dmg"
                        Remove-Item $stage -Recurse -Force
                    }
                }
            }
            'ios' {
                Say 'iOS -> .ipa (native; sandboxed macOS runner required)'
                if ($env:OS -eq 'Windows_NT') {
                    Note 'Skipped on Windows host - CI/sandbox macOS runner produces the .ipa. NOT a web build.'
                } else {
                    & $flutter build ipa --release 2>$null
                    if ($LASTEXITCODE -eq 0 -and (Test-Path 'build/ios/ipa')) {
                        Copy-Item (Get-ChildItem 'build/ios/ipa' -Filter *.ipa | Select-Object -First 1).FullName "$out\$prefix-ios.ipa" -Force
                    } else {
                        Note 'Signed IPA unavailable; producing unsigned .ipa (sign later with your identity).'
                        & $flutter build ios --release --no-codesign
                        $bundled = Get-ChildItem 'build/ios/iphoneos' -Filter *.app -Recurse | Select-Object -First 1
                        if ($bundled) {
                            $payload = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N') + '\Payload')
                            New-Item -ItemType Directory -Force -Path $payload | Out-Null
                            Copy-Item $bundled.FullName $payload -Recurse -Force
                            Push-Location (Split-Path $payload -Parent)
                            try { & zip -qry "$out\$prefix-ios-unsigned.ipa" Payload } finally { Pop-Location }
                        }
                    }
                }
            }
        }
    }
}
finally { Pop-Location }

# Intentionally NO web target: Universal Dev never emits a web app.
Say "Done. Native artifacts in $out"
Get-ChildItem $out -File | Select-Object Name, @{n='MB';e={[math]::Round($_.Length/1MB,1)}} | Format-Table -AutoSize
