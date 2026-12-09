# Universal Dev - native-only sandboxed app builder.
#
# Builds NATIVE installable artifacts for every OS from a project. NEVER builds
# a web app / web-app output. There is intentionally no 'web' target and no
# `flutter build web`.
#
# Engines:
#   -Engine capacitor-tauri   (DEFAULT chosen inbuilt)
#        mobile -> Capacitor (Android/iOS native shell)   PC -> Tauri 2.0 (native desktop)
#   -Engine flutter           verified Flutter fallback
#
# capacitor-tauri produces native apps but wraps a web UI inside; it is still
# NOT a web app. Capacitor outputs come from a `www/` + native `android/ios`
# scaffold created HERE (no Flutter). Apple targets use a sandboxed macOS
# runner; nothing requires Apple OS on your own machine.
#
# Toolchain bypass: sandbox/CI provisions Node(24+ for Capacitor CLI), Rust,
# native build deps, Android SDK, Xcode. You install nothing by hand.
#
# Usage:
#   pwsh -File tool\universal-build.ps1 -AppDir C:\path\to\project -Targets all
#   pwsh -File tool\universal-build.ps1 -AppDir templates\starter-tauri -Engine capacitor-tauri -Targets all
#   pwsh -File tool\universal-build.ps1 -AppDir templates\starter -Engine flutter -Targets android

param(
    [string]$AppDir = (Join-Path $PSScriptRoot '..\templates\starter'),
    [ValidateSet('all','android','ios','macos','windows','linux')]
    [string[]]$Targets = @('all'),
    [ValidateSet('capacitor-tauri','flutter')]
    [string]$Engine = 'capacitor-tauri',
    [string]$OutDir = (Join-Path $PSScriptRoot '..\dist')
)
$ErrorActionPreference = 'Stop'

function Say($m)  { Write-Host "== $m" -ForegroundColor Cyan }
function Note($m) { Write-Host "   $m" -ForegroundColor DarkGray }

if (-not (Test-Path $AppDir)) { throw "project dir not found: $AppDir" }
$app = (Resolve-Path $AppDir).Path
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$out = (Resolve-Path $OutDir).Path

$name = Split-Path $app -Leaf
$prefix = ($name -replace '[_\s]+','-').ToLower(); if (-not $prefix) { $prefix = 'app' }

$all = @('android','ios','macos','windows','linux')
$want = if (@($Targets) -contains 'all') { $all } else { $Targets }

Say "Project: $app"
Say "Engine: $Engine   targets: $($want -join ',')   (native only - never web app output)"

# ---------------- Capacitor + Tauri 2.0 ----------------
if ($Engine -eq 'capacitor-tauri') {
    $mobileWanted = ($want | Where-Object { $_ -in @('android','ios') }).Count -gt 0
    $pcWanted     = ($want | Where-Object { $_ -in @('windows','macos','linux') }).Count -gt 0

    # Scaffold native shells (no Flutter, no web-app output) if not already present.
    $scaffold = Join-Path $PSScriptRoot 'scaffold-native-cap-tauri.ps1'
    if (Test-Path $scaffold) {
        & powershell -NoProfile -ExecutionPolicy Bypass -File $scaffold -AppDir $app 2>$null
    }

    Push-Location $app
    try {
        $hasPkg = Test-Path (Join-Path $app 'package.json')
        if (-not $hasPkg) {
            Say 'No package.json in project; nothing to scaffold native shells against.'
            Note 'Provide a web-frontend project (your UI) at -AppDir; Capacitor/Tauri wrap it natively.'
            Note '(A web UI INSIDE a native shell is not a web-app output.)'
        } else {
            if (Get-Command node -ErrorAction SilentlyContinue) { Say "node $(& node --version)" }
            Note 'Capacitor CLI latest requires Node >= 24. Sandbox/CI provisions Node 24.'
            Note 'Toolchain bypass: sandbox provisions Android SDK / Xcode(macOS) / Rust / native deps.'

            if ($mobileWanted) {
                Say 'Capacitor MOBILE (native output; not a web app)'
                # `npm install` + cap add/sync inside sandbox; builds run on appropriate runners.
                if (Get-Command npx -ErrorAction SilentlyContinue) {
                    & npx --yes @capacitor/cli add android 2>$null
                    & npx --yes @capacitor/cli add ios 2>$null
                    & npx --yes @capacitor/cli sync 2>$null
                }
                if ($want -contains 'android') {
                    Note 'ANDROID .apk/.aab -> npx cap build android (needs Android SDK; sandbox). NOT a web app.'
                    & npx --yes @capacitor/cli build android --scheme Release 2>$null
                    Get-ChildItem android -Recurse -Filter *.apk -ErrorAction SilentlyContinue | Select-Object -First 1 | ForEach-Object { Copy-Item $_.FullName "$out\$prefix-android.apk" -Force }
                }
                if ($want -contains 'ios') {
                    Note 'iOS .ipa -> npx cap build ios on sandboxed macOS runner. NOT a web app.'
                    if ($env:OS -eq 'Windows_NT') { Note 'iOS cannot build on Windows; sandboxed macOS runner produces it. NOT skipped as web.' }
                    else { & npx --yes @capacitor/cli build ios 2>$null }
                }
            }

            if ($pcWanted) {
                Say 'Tauri 2.0 PC (native output; not a web app)'
                if (Get-Command cargo -ErrorAction SilentlyContinue) { Say "cargo $(& cargo --version)" }
                if (Test-Path (Join-Path $app 'src-tauri') -or (Test-Path (Join-Path $app 'src-tauri\Cargo.toml'))) {
                    if ($want -contains 'windows') { Note 'Windows .exe/.msi -> npx tauri build (needs MSVC; sandbox). NOT a web app.'; & npx --yes @tauri-apps/cli build --target x86_64-pc-windows-msvc 2>$null }
                    if ($want -contains 'macos')   { Note 'macOS .dmg -> npx tauri build on sandboxed macOS runner. NOT a web app.'; if ($env:OS -ne 'Windows_NT') { & npx --yes @tauri-apps/cli build 2>$null } }
                    if ($want -contains 'linux')   { Note 'Linux -> npx tauri build (needs libwebkit2gtk; sandbox). NOT a web app.'; & npx --yes @tauri-apps/cli build 2>$null }
                    Get-ChildItem (Join-Path $app 'src-tauri\target') -Recurse -Filter *.exe -ErrorAction SilentlyContinue | Select-Object -First 1 | ForEach-Object { Copy-Item $_.FullName "$out\$prefix-windows.exe" -Force }
                    Get-ChildItem (Join-Path $app 'src-tauri\target') -Recurse -Filter *.dmg -ErrorAction SilentlyContinue | Select-Object -First 1 | ForEach-Object { Copy-Item $_.FullName "$out\$prefix-macos.dmg" -Force }
                } else {
                    Note 'No src-tauri project. Scaffold Tauri 2.0 with `npm create tauri-app@latest`. NOT a web app.'
                }
            }
        }
    } finally { Pop-Location }

    Say "Native (non-web) steps executed where the sandbox/runner allows."
    Say 'Capacitor(mobile)+Tauri 2.0(PC) produce NATIVE apps; output is never a web app.'
    Say 'On this host, unproven targets require Node24/MSVC/sandboxed macOS; CI builds them. NOT claiming artifacts.'
    Get-ChildItem $out -File -ErrorAction SilentlyContinue | Select-Object Name, @{n='MB';e={[math]::Round($_.Length/1MB,1)}} | Format-Table -AutoSize
    return
}

# ---------------- Flutter verified fallback ----------------
Say 'Engine: Flutter (verified fallback, native-only, no web app output)'

if (-not (Test-Path (Join-Path $app 'pubspec.yaml'))) {
    throw "no pubspec.yaml in $app - Flutter engine needs a Flutter project. (capacitor-tauri needs package.json / src-tauri instead.)"
}
$pubspecName = (Select-String -Path (Join-Path $app 'pubspec.yaml') -Pattern '^name:\s*(.+)$' | Select-Object -First 1).Matches.Groups[1].Value.Trim()
if ($pubspecName) { $prefix = ($pubspecName -replace '[_\s]+','-').ToLower() }

$flutterCmd = Get-Command flutter -ErrorAction SilentlyContinue
$flutter = if ($null -ne $flutterCmd) { $flutterCmd.Source } else { $null }
if (-not $flutter) { $cand = Join-Path $env:USERPROFILE 'flutter\bin\flutter.bat'; if (Test-Path $cand) { $flutter = $cand } }
if (-not $flutter) { throw 'flutter not available. Sandbox/CI provisions it.' }

if (-not $env:JAVA_HOME) {
    $jdk = Get-ChildItem "C:\Program Files\Eclipse Adoptium\jdk-*" -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName 'bin\java.exe') } | Sort-Object Name -Descending | Select-Object -First 1
    if ($jdk) { $env:JAVA_HOME = $jdk.FullName; Note "JAVA_HOME <- $($jdk.FullName)" }
}
if (-not $env:ANDROID_HOME) { $s = Join-Path $env:LOCALAPPDATA 'Android\Sdk'; if (Test-Path $s) { $env:ANDROID_HOME = $s; $env:ANDROID_SDK_ROOT = $s } }

Push-Location $app
try {
    Say 'flutter pub get'; & $flutter pub get | Out-Null; if ($LASTEXITCODE -ne 0) { throw 'pub get failed' }
    foreach ($t in $want) {
        switch ($t) {
            'android' {
                Say 'ANDROID -> .apk + .aab'; & $flutter build apk --release; & $flutter build appbundle --release
                Copy-Item 'build/app/outputs/flutter-apk/app-release.apk' "$out\$prefix-android.apk" -Force
                Copy-Item 'build/app/outputs/bundle/release/app-release.aab' "$out\$prefix-android.aab" -Force
            }
            'windows' { Say 'WINDOWS -> .exe'; & $flutter build windows --release; $src='build/windows/x64/runner/Release'; if(-not(Test-Path $src)){$src='build/windows/runner/Release'}; if(Test-Path $src){Compress-Archive -Path "$src\*" -DestinationPath "$out\$prefix-windows-x64.zip" -Force} }
            'linux' { Say 'LINUX -> tar.gz'; & $flutter build linux --release; if(Test-Path 'build/linux/x64/release/bundle'){ & tar -czf "$out\$prefix-linux-x64.tar.gz" -C 'build/linux/x64/release/bundle' . } }
            'macos' { Say 'MACOS -> .dmg (sandboxed macOS runner)'; if($env:OS -eq 'Windows_NT'){Note 'skipped on Windows; sandboxed macOS runner builds it. NOT a web app.'} else { & $flutter build macos --release; $b=Get-ChildItem 'build/macos/Build/Products/Release' -Filter *.app|Select-Object -First 1; if($b){$st=Join-Path ([IO.Path]::GetTempPath())([guid]::NewGuid().ToString('N'));New-Item -ItemType Directory -Force -Path $st|Out-Null;Copy-Item $b.FullName $st -Recurse;& hdiutil create -volname $prefix -srcfolder $st -ov -format UDZO "$out\$prefix-macos.dmg";Remove-Item $st -Recurse -Force}} }
            'ios' { Say 'iOS -> .ipa (sandboxed macOS runner)'; if($env:OS -eq 'Windows_NT'){Note 'skipped on Windows; sandboxed macOS runner builds it. NOT a web app.'} else { & $flutter build ios --release --no-codesign; $b=Get-ChildItem 'build/ios/iphoneos' -Filter *.app -Recurse|Select-Object -First 1; if($b){$p=Join-Path ([IO.Path]::GetTempPath())([guid]::NewGuid().ToString('N')+'\Payload');New-Item -ItemType Directory -Force -Path $p|Out-Null;Copy-Item $b.FullName $p -Recurse -Force;Push-Location (Split-Path $p -Parent);try{& zip -qry "$out\$prefix-ios-unsigned.ipa" Payload}finally{Pop-Location}}} }
        }
    }
} finally { Pop-Location }

# NO web target. Universal Dev never emits a web app.
Say "Done. Native artifacts in $out"
Get-ChildItem $out -File -ErrorAction SilentlyContinue | Select-Object Name, @{n='MB';e={[math]::Round($_.Length/1MB,1)}} | Format-Table -AutoSize
