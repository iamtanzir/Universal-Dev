# Browser extensions

Universal Dev can build one extension codebase for every major browser.

## What the extension is

`extension/` is a small, genuinely useful developer tool: **Universal Dev
Inspector**. It reads the active tab and shows:

- title, URL, host
- viewport size, device pixel ratio, language
- platform and user agent

with **Copy URL** and **Copy all** buttons.

It is not a notes app, not a web app product, and not tied to any external
service. No data leaves the browser.

## Supported browsers

| Browser | Package | How to install |
|---|---|---|
| Chrome | `ud-chromium.zip` | `chrome://extensions` → Developer mode → Load unpacked |
| Edge | `ud-chromium.zip` | `edge://extensions` → Load unpacked |
| Brave | `ud-chromium.zip` | `brave://extensions` |
| Opera | `ud-chromium.zip` | `opera://extensions` |
| Vivaldi | `ud-chromium.zip` | `vivaldi://extensions` |
| Arc / other Chromium | `ud-chromium.zip` | same |
| Firefox | `ud-firefox.zip` | `about:debugging` → Load Temporary Add-on, or sign at addons.mozilla.org |
| Safari (macOS/iOS) | `safari/` source | convert with Xcode on macOS (below) |

## Build

```powershell
pwsh -File extension\build.ps1
```

Output in `dist/extension/`:

```
ud-chromium.zip   Chrome, Edge, Brave, Opera, Vivaldi, Arc
ud-firefox.zip    Firefox (adds browser_specific_settings.gecko.id)
safari/           source for the Safari converter
```

Chromium and Firefox share the same popup, CSS and JS. The build script only
injects Firefox's Gecko ID, which Firefox needs for signing.

## Safari

Safari Web Extensions must be wrapped in an Xcode project, which exists only
on macOS:

```bash
xcrun safari-web-extension-converter dist/extension/safari \
  --app-name "Universal Dev" \
  --bundle-identifier com.iamtanzir.universaldev.safari
```

Then open the generated project in Xcode, select a team, and run. This is the
sandboxed macOS runner in CI, or your own Mac if you have one. See
[APPLE_SIGNING.md](../docs/APPLE_SIGNING.md).

## API compatibility

The popup uses:

```js
const api = (typeof browser !== 'undefined' && browser.runtime) ? browser : chrome;
```

so `browser.*` (Firefox/Safari) and `chrome.*` (Chromium) both work from one
file.

## Permissions

| Permission | Why |
|---|---|
| `activeTab` | read the current tab only when you click the action |
| `scripting` | measure the viewport in the page |
| `clipboardWrite` | the copy buttons |

No host permissions, no storage, no network calls.

## CI

- `.github/workflows/native.yml` → job **Browser extension**
- `.github/workflows/release.yml` → the extension packages are part of every release

## Credit

Developed by Tanzir Ahmed (https://github.com/iamtanzir) · GPL-3.0 ·
Support for Buying Coffee: https://www.supportkori.com/tanzirahmed
