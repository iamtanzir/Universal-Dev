# Universal Dev — regenerate every platform icon from one master PNG.
#
#   pwsh -File tool\icons.ps1
#
# Master: app\assets\icon\app_icon.png (1024x1024)
# Writes: Android mipmaps, iOS AppIcon set, macOS appiconset, web icons, Windows .ico

param(
    [string]$Master = ""
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
if (-not $Master) { $Master = Join-Path $root 'app\assets\icon\app_icon.png' }
if (-not (Test-Path $Master)) { throw "Master icon missing: $Master" }

$app = Join-Path $root 'app'
$source = [System.Drawing.Image]::FromFile($Master)

function Resize-To($path, $size) {
    $dir = Split-Path -Parent $path
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $bmp = New-Object System.Drawing.Bitmap($size, $size)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.DrawImage($source, 0, 0, $size, $size)
    $g.Dispose()
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

function New-Ico($path, $sizes) {
    # PNG-compressed ICO (supported by Windows Vista and later).
    $pngs = @()
    foreach ($s in $sizes) {
        $tmp = Join-Path $env:TEMP ("ico_" + $s + "_" + [guid]::NewGuid().ToString('N') + ".png")
        Resize-To $tmp $s
        $pngs += , @($s, [IO.File]::ReadAllBytes($tmp))
        Remove-Item $tmp -Force
    }

    $dir = Split-Path -Parent $path
    New-Item -ItemType Directory -Force -Path $dir | Out-Null

    $fs = [IO.File]::Create($path)
    $bw = New-Object IO.BinaryWriter($fs)

    $bw.Write([UInt16]0)                # reserved
    $bw.Write([UInt16]1)                # type = icon
    $bw.Write([UInt16]$pngs.Count)      # count

    $offset = 6 + (16 * $pngs.Count)
    foreach ($entry in $pngs) {
        $size = $entry[0]
        $bytes = $entry[1]
        $dim = if ($size -ge 256) { 0 } else { $size }
        $bw.Write([Byte]$dim)
        $bw.Write([Byte]$dim)
        $bw.Write([Byte]0)              # palette
        $bw.Write([Byte]0)              # reserved
        $bw.Write([UInt16]1)            # planes
        $bw.Write([UInt16]32)           # bit depth
        $bw.Write([UInt32]$bytes.Length)
        $bw.Write([UInt32]$offset)
        $offset += $bytes.Length
    }
    foreach ($entry in $pngs) { $bw.Write([Byte[]]$entry[1]) }

    $bw.Close(); $fs.Close()
}

# ── Android ──────────────────────────────────────────────────────────────────
$android = @{ 'mdpi' = 48; 'hdpi' = 72; 'xhdpi' = 96; 'xxhdpi' = 144; 'xxxhdpi' = 192 }
foreach ($k in $android.Keys) {
    Resize-To (Join-Path $app "android\app\src\main\res\mipmap-$k\ic_launcher.png") $android[$k]
}
Write-Host "Android mipmaps: $($android.Count)" -ForegroundColor Green

# ── iOS ──────────────────────────────────────────────────────────────────────
$iosDir = Join-Path $app 'ios\Runner\Assets.xcassets\AppIcon.appiconset'
$ios = @{
    'Icon-App-20x20@1x.png'   = 20
    'Icon-App-20x20@2x.png'   = 40
    'Icon-App-20x20@3x.png'   = 60
    'Icon-App-29x29@1x.png'   = 29
    'Icon-App-29x29@2x.png'   = 58
    'Icon-App-29x29@3x.png'   = 87
    'Icon-App-40x40@1x.png'   = 40
    'Icon-App-40x40@2x.png'   = 80
    'Icon-App-40x40@3x.png'   = 120
    'Icon-App-60x60@2x.png'   = 120
    'Icon-App-60x60@3x.png'   = 180
    'Icon-App-76x76@1x.png'   = 76
    'Icon-App-76x76@2x.png'   = 152
    'Icon-App-83.5x83.5@2x.png' = 167
    'Icon-App-1024x1024@1x.png' = 1024
}
foreach ($k in $ios.Keys) { Resize-To (Join-Path $iosDir $k) $ios[$k] }
Write-Host "iOS icons: $($ios.Count)" -ForegroundColor Green

# ── macOS ────────────────────────────────────────────────────────────────────
$macDir = Join-Path $app 'macos\Runner\Assets.xcassets\AppIcon.appiconset'
foreach ($s in 16, 32, 64, 128, 256, 512, 1024) {
    Resize-To (Join-Path $macDir "app_icon_$s.png") $s
}
Write-Host "macOS icons: 7" -ForegroundColor Green

# ── Web ──────────────────────────────────────────────────────────────────────
$webDir = Join-Path $app 'web'
Resize-To (Join-Path $webDir 'favicon.png') 64
Resize-To (Join-Path $webDir 'icons\Icon-192.png') 192
Resize-To (Join-Path $webDir 'icons\Icon-512.png') 512
Resize-To (Join-Path $webDir 'icons\Icon-maskable-192.png') 192
Resize-To (Join-Path $webDir 'icons\Icon-maskable-512.png') 512
Write-Host "Web icons: 5" -ForegroundColor Green

# ── Windows ──────────────────────────────────────────────────────────────────
New-Ico (Join-Path $app 'windows\runner\resources\app_icon.ico') @(16, 24, 32, 48, 64, 128, 256)
Write-Host "Windows .ico: 7 sizes" -ForegroundColor Green

# ── Browser extension ────────────────────────────────────────────────────────
$extDir = Join-Path $root 'extension\icons'
foreach ($s in 16, 32, 48, 128) { Resize-To (Join-Path $extDir "icon-$s.png") $s }
Write-Host "Extension icons: 4" -ForegroundColor Green

$source.Dispose()
Write-Host "`nDone." -ForegroundColor Cyan
