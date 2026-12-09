---
name: svg-logo
description: >-
  SVG-first brand asset pipeline. Author ONE structured, editable SVG master,
  then derive every raster (PNG/ICO/ICNS) for every platform at its exact
  target size. Use when creating or changing an app logo, icon set, favicon,
  store asset or any brand mark that must stay crisp from 16 px to 1024 px.
---

# SVG-first logo pipeline

Distilled from the *SVG-anything* generation approach (multimodal SVG
models such as Baidu's MIT-licensed Unlimited-SVG): the model's real lesson is
that **SVG is the source of truth** and rasters are projections of it.

## Principles

1. **One vector master.** Keep the logo at `branding/<app>.svg` with a
   `viewBox` and no baked-in pixel size. Everything else is generated.
2. **Structured and editable.** Group by meaning (`<g id="mark">`,
   `<defs>` gradients). No flat traced soup, no embedded bitmap.
3. **Exact-size rendering.** Render the SVG at each target's real pixel size
   (swap `width`/`height`, keep `viewBox`). Never upscale a small PNG.
4. **Large canvas first when the source is an image.** For image→SVG, pad to a
   square 2048×2048 canvas preserving aspect ratio, composite transparency on
   white, then render down. Low temperature for geometry/text, higher for
   organic art.
5. **Platform matrix is generated, not hand-drawn:**

   | Platform | Sizes |
   |---|---|
   | Android | mipmap 48 / 72 / 96 / 144 / 192 |
   | iOS | 20…1024 (15 entries) |
   | macOS | 16 / 32 / 64 / 128 / 256 / 512 / 1024 + `.icns` |
   | Windows | `.ico` 16 / 24 / 32 / 48 / 64 / 128 / 256 |
   | Web | favicon 64, 192, 512, maskable 192 / 512 |
   | Tauri | `tauri icon` from the 1024 master |

6. **Safe zone.** Maskable icons and the macOS squircle need ~10% padding;
   the mark must survive a circular crop.
7. **Deterministic.** Same SVG + same renderer = same bytes. Pin the
   renderer (e.g. `sharp`) and commit the master.

## Command

```powershell
cd tool/svg-icons
npm install
node render.mjs          # renders branding/universal-dev.svg everywhere
```

## Checks

- Open the SVG at 16 px and 1024 px: strokes must remain legible at 16 px.
- Verify `.ico` and `.icns` load (Windows Explorer / macOS Finder).
- Rebuild the Tauri icons after the master changes:
  `cd templates/starter-tauri && npm run icon`.
