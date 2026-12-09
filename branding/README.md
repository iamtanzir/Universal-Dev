# Branding

One vector master, every raster derived from it.

```
branding/
├── universal-dev.svg        ← master (structured, editable, viewBox only)
└── exports/
    ├── ads/                 ← IAB / ad-network sizes
    │   ├── 320x50.png        mobile banner
    │   ├── 320x100.png      large mobile banner
    │   ├── 300x250.png      medium rectangle (MREC)
    │   ├── 336x280.png      large rectangle
    │   ├── 468x60.png       banner
    │   ├── 728x90.png       leaderboard
    │   ├── 970x90.png       super leaderboard
    │   ├── 970x250.png      billboard
    │   ├── 120x600.png      skyscraper
    │   ├── 160x600.png      wide skyscraper
    │   ├── 300x600.png      half page
    │   ├── 250x250.png      square
    │   └── 200x200.png      small square
    ├── social/              ← posts, stories, headers, video art
    │   ├── 1200x628.png     link ad / Open Graph
    │   ├── 1080x1080.png    square post
    │   ├── 1080x1920.png    story
    │   ├── 1500x500.png     X / Twitter header
    │   ├── 1280x720.png     YouTube thumbnail
    │   └── 2560x1440.png    YouTube channel art
    └── store/               ← store & repo banners
        ├── play-feature-graphic-1024x500.png
        ├── open-graph-1200x630.png
        ├── github-social-1280x640.png
        └── readme-hero-1600x900.png
```

## Regenerate

```powershell
cd tool/svg-icons
npm install
node render.mjs
```

The script also writes every platform icon:

| Platform | Assets |
|---|---|
| Android | mipmap 48–192 `ic_launcher`, `ic_launcher_round`, adaptive `foreground` + `monochrome`, `mipmap-anydpi-v26/*.xml`, `values/ic_launcher_background.xml` |
| iOS | 15 AppIcon sizes |
| macOS | 16–1024 + `app_icon.icns` |
| Windows | `app_icon.ico` (16–256) |
| Web | favicon, 192/512, maskable 192/512 |
| Flutter / Tauri | 1024 master `app_icon.png`, then `npm run icon` in `templates/starter-tauri` |

No upscaling: each raster is rendered from the SVG at its exact size.
