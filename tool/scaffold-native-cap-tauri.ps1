# Scaffolds native shells for Capacitor (mobile) + Tauri 2.0 (PC) around a web-UI
# project. Output is NATIVE apps, never a web-app output. Idempotent.
param([string]$AppDir)

$ErrorActionPreference = 'Stop'
$app = (Resolve-Path $AppDir).Path
Write-Host "scaffold-native-cap-tauri: $app" -ForegroundColor Cyan

$pkg = Join-Path $app 'package.json'
$appName = 'universal-app'
if (Test-Path $pkg) {
    try { $appName = (Get-Content $pkg -Raw | ConvertFrom-Json).name; if (-not $appName) { $appName = 'universal-app' } } catch { $appName = 'universal-app' }
}

# web UI input dir for native shells (not a web-app output)
$www = Join-Path $app 'www'
if (-not (Test-Path $www)) { New-Item -ItemType Directory -Force -Path $www | Out-Null }
if (-not (Test-Path (Join-Path $www 'index.html'))) {
    @"
<!doctype html><html><head><meta charset="utf-8"><title>$appName</title></head>
<body><h1>$appName</h1><p>Native shell sample input. Replace with your app UI. Not a web-app output.</p></body></html>
"@ | Set-Content (Join-Path $www 'index.html') -Encoding UTF8
}

# Capacitor config (native; no web-app output)
$capJson = Join-Path $app 'capacitor.config.json'
if (-not (Test-Path $capJson)) {
    @{
        appId = "com.iamtanzir.$($appName -replace '[^a-zA-Z0-9]','')"
        appName = $appName
        webDir = "www"
    } | ConvertTo-Json | Set-Content $capJson -Encoding UTF8
}

# Tauri 2.0 minimal scaffold (native; no web-app output)
$srcTauri = Join-Path $app 'src-tauri'
if (-not (Test-Path $srcTauri)) { New-Item -ItemType Directory -Force -Path (Join-Path $srcTauri 'src') | Out-Null; New-Item -ItemType Directory -Force -Path (Join-Path $srcTauri 'icons') | Out-Null }
$tauriConf = Join-Path $srcTauri 'tauri.conf.json'
if (-not (Test-Path $tauriConf)) {
    @{
        productName = $appName
        version = "1.0.0"
        identifier = "com.iamtanzir.$($appName -replace '[^a-zA-Z0-9]','')"
        build = @{
            frontendDist = "../www"
            devUrl = $null
            beforeBuildCommand = $null
            beforeDevCommand = $null
        }
        app = @{
            windows = @(@{ title = $appName; width = 1024; height = 768; resizable = $true; fullscreen = $false })
            security = @{ csp = $null }
        }
        bundle = @{
            active = $true
            targets = "all"
            icon = @("icons/32x32.png","icons/128x128.png","icons/128x128@2x.png","icons/icon.icns","icons/icon.ico")
        }
    } | ConvertTo-Json -Depth 8 | Set-Content $tauriConf -Encoding UTF8
}
$cargoToml = Join-Path $srcTauri 'Cargo.toml'
if (-not (Test-Path $cargoToml)) {
    @"
[package]
name = "$($appName -replace '[^a-zA-Z0-9_-]','-')"
version = "1.0.0"
description = "Universal Dev Tauri 2.0 native app"
edition = "2021"

[lib]
name = "$(($appName -replace '[^a-zA-Z0-9_-]','_') + '_lib')"
crate-type = ["staticlib", "cdylib", "rlib"]

[build-dependencies]
tauri-build = { version = "2", features = [] }

[dependencies]
tauri = { version = "2", features = [] }
"@ | Set-Content $cargoToml -Encoding UTF8
}
$libRs = Join-Path $srcTauri 'src\lib.rs'
if (-not (Test-Path $libRs)) {
    @"
#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
"@ | Set-Content $libRs -Encoding UTF8
}
$mainRs = Join-Path $srcTauri 'src\main.rs'
if (-not (Test-Path $mainRs)) {
    @"
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

fn main() {
    app_lib::run();
}
"@ | Set-Content $mainRs -Encoding UTF8
}

Write-Host "scaffolded capacitor.config.json + src-tauri (Tauri 2.0). Native output; not a web app." -ForegroundColor Green
