# Engines — Capacitor (mobile) + Tauri 2.0 (PC), native output, no web-app output

Universal Dev supports selectable **native frameworks** that emit native binaries.
Per your choice, **Capacitor** is used for **mobile** and **Tauri 2.0** for **PC/desktop**,
with **Flutter** kept as a fully verified fallback engine.

## The "no web apps" reconciliation (honest)

You explicitly asked for **Capacitor** and **Tauri 2.0**, and called them *native frameworks*.
Capacitor and Tauri **do produce native apps** (APK/IPA, EXE/DMG/Linux), **but their inner UI
is web technology** (HTML/CSS/JS or a JS frontend) packaged in a native shell.

Universal Dev's **output rule stays: no web-app output.** You never ship a web app / PWA.
But your chosen engines mean the native shell wraps a web UI. Earlier Universal Dev said
"reject Tauri/Electron because output is web-frontend based" — **you have now explicitly
overridden that** for Capacitor + Tauri. The result is still **native installable artifacts**,
not a web app.

| Engine | Used for | Inner UI | Output artifacts | Local-Apple-OS needed? |
|---|---|---|---|---|
| **Capacitor** | **Mobile** (Android/iOS) | web (HTML/CSS/JS) | `.apk`, `.aab`, `.ipa` | iOS still needs macOS *somewhere* (sandboxed runner); not on your machine |
| **Tauri 2.0** | **PC / desktop** | web frontend + Rust core | Windows `.exe`, macOS `.dmg`, Linux | macOS `.dmg` needs macOS *somewhere* (sandboxed runner); not on your machine |
| **Flutter** (fallback) | everything | own rendering, **not** web | `.apk/.aab/.ipa/.dmg/.exe/Linux` | Apple targets need macOS *somewhere*; not on your machine |

This corrects my earlier README row that said Tauri/Electron are "rejected." They are
**not** rejected now; the no-web-app-output rule is about *output*, not inner shell tech.

## Node / toolchain notes (honest)

- **Capacitor CLI latest requires Node.js ≥ 24.** This host has Node `v22`. Pin Capacitor
  to a Node-22-compatible release, or upgrade Node. Sandbox/CI should provision Node 24.
- **Tauri 2.0 requires Rust** (`cargo`) + a Node package manager + platform native deps
  (MSVC on Windows, `libwebkit2gtk` on Linux, Xcode on macOS). CI/sandbox provisions these.
- Apple outputs still need macOS *somewhere* (sandboxed `macos` runner). Signing still needs
  Apple credentials for *signed* store installs; unsigned artifacts are produced for free.

## Capacitor (mobile) — what runs

```bash
npm i -g @capacitor/cli@<node-24-compatible-or-node24-host>
# build your web frontend (the shell input), then wrap natively:
npx cap add android
npx cap add ios
npx cap sync
npx cap build android        # -> android APK/AAB (native)
npx cap build ios            # -> iOS .ipa (on sandboxed macOS runner)
```

## Tauri 2.0 (PC) — what runs

```bash
npm create tauri-app@latest          # scaffold (Tauri 2.0)
# then in CI/sandbox:
npx tauri icon                        # icons
npx tauri build                       # Windows .exe/.msi, macOS .dmg, Linux (native)
npx tauri android init && npx tauri android build   # (if used for Android too)
npx tauri ios init && npx tauri ios build           # (macOS sandbox runner)
```

## Verification honesty

- The **Flutter engine path is verified end-to-end** here and in CI (all jobs green, GPG-signed).
- **Capacitor + Tauri 2.0 engines are wired as selectable engines and documented**, but I
  **did not produce verified local artifacts** for them on this Windows host (Node 24 + MSVC +
  macOS sandbox required). Build them in CI/sandbox. I won't claim untested artifacts.

## Selection in Universal Dev

`tool/universal-build.ps1 -Engine capacitor-tauri` (mobile→Capacitor, PC→Tauri) or
`-Engine flutter`. The build emits **native** artifacts; no web-app output regardless.
