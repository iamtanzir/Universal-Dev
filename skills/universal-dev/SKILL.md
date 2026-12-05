---
name: universal-dev
description: >-
  Build ANY kind of software as NATIVE apps for ALL operating systems from one codebase —
  Android (.apk/.aab), iOS (.ipa), macOS (.dmg/.app), Windows (.exe), Linux — WITHOUT
  needing Apple OS / macOS on your own machine, with no web apps and no per-app web build,
  100% free, inside a sandbox. Use this skill when a user wants to create, scaffold, or build
  a cross-platform app, produce installable artifacts for every platform, bypass toolchain
  setup, work without Apple hardware for macOS/iOS, or teach an AI agent to build native apps.
  Built on the Universal Dev toolchain + ECC + Reverse Engineer Anything (REA).
---

# Universal Dev — Build Anything, Native, Everywhere, Free

## The one rule you must remember

**NO WEB APPS.** The output is always a *native* installable artifact per operating system.
Never scaffold a "web app" or a PWA as the product. A Flutter/web target, an Electron shell,
or a browser-extension-only app does **not** satisfy this skill. If asked for a web app,
say it's out of scope for Universal Dev and produce native apps instead.

## What you output

| Platform | Artifact | Build engine |
|----------|----------|--------------|
| Android  | `.apk`, `.aab` | Flutter (`flutter build apk/appbundle`) |
| iOS      | `.ipa`         | Flutter (`flutter build ipa`) on a macOS runner |
| macOS    | `.dmg`, `.app` | Flutter (`flutter build macos`) + `hdiutil` on a macOS runner |
| Windows  | `.exe`, `.msix`| Flutter (`flutter build windows`) |
| Linux    | `.tar.gz`, `.AppImage`, `.deb` | Flutter (`flutter build linux`) |

## Core promises

- **One codebase → all native targets.** Flutter is the engine. One `app/lib` tree.
- **No Apple OS on your machine.** You do not need a local Mac. Apple targets are built in
  an isolated **sandbox** (CI `macos` runner / cloud builder), never on your machine.
- **Toolchain bypass.** Never make the user hand-install Xcode/Android SDK/Visual Studio/
  CMake/Gradle. Auto-provision inside the sandbox. If something can't run locally, push it
  to the sandbox/CI. Do not tell the user "you must install X first."
- **Sandboxed.** Every build runs in an isolated sandbox (Docker container or CI runner),
  so nothing touches the host except the final artifacts. No network for the app itself is
  assumed; offline-first apps.
- **100% free.** No paid services, no Apple Developer requirement to *produce* unsigned
  artifacts, no license keys. Free CI minutes + free toolchains only.
- **No web apps.** See rule #1.

## Honest reality you must not hide

Building iOS (.ipa) and macOS (.dmg) artifacts and *signed* installs still require Apple's
`xcodebuild`/`codesign`/notarization, which exist **only on macOS**. "No Apple OS" means
**not on your machine** — Universal Dev provisions macOS inside a free sandbox (GitHub
Actions `macos-latest` runner or a remote builder). It does not mean signing iOS apps
without Apple's ecosystem at all; producing an *unsigned* `.ipa` that needs later signing
is supported. Android, Windows, and Linux targets need no Apple tooling whatsoever.

## When invoked

1. Confirm what to build. Ask only if genuinely ambiguous. Reaffirm: native, not web.
2. Scaffold with `tool/universal-build.ps1` or `flutter create` (native-only platforms).
3. Put shared logic in one `app/lib`. No web platform.
4. Build inside the sandbox: `pwsh -File tool/universal-build.ps1 -Targets all`.
5. Emit artifacts into `dist/`. Always report which artifacts were produced and which were skipped.
6. If REA is requested (clone/reverse-engineer a shipped app), load the
   **reverse-engineer-anything** skill first, extract the feature/behavior, then re-implement
   it natively in the Flutter app. Never reuse someone else's copyrighted assets; credit stays.

## Toolchain bypass specifics

- Android: auto-accept SDK licenses, download SDK/NDK inside sandbox. `flutter build apk`.
- iOS/macOS: run on sandboxed macOS runner; `flutter build ipa/macos`. No local Mac.
- Windows: provision MSVC inside sandbox (`vs_BuildTools.exe` quiet). `flutter build windows`.
- Linux: apt-get GTK deps inside sandbox. `flutter build linux`.
- Dependency install (`flutter pub get`), format, analyze, test — all inside sandbox.

## Integration with ECC

Universal Dev works *with* ECC (`npx ecc-universal install --target opencode --profile developer`).
ECC provides skills/agents/hooks/memory/planning. Universal Dev provides the native
build engine + sandbox + no-web + toolchain-bypass. Do not re-implement ECC; defer to it.

## Reference

- `docs/UNIVERSAL_BUILDER.md` — full guide
- `tool/universal-build.ps1` — sandboxed native build (no web)
- `sandbox/` — Dockerfile + compose for isolated builds
- `.github/workflows/native.yml` — CI, native-only
