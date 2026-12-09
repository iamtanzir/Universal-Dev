---
name: universal-dev
description: >-
  Build ANY kind of software as NATIVE apps for ALL operating systems from one codebase —
  Android (.apk/.aab), iOS (.ipa), macOS (.dmg/.app), Windows (.exe), Linux — WITHOUT
  needing Apple OS / macOS on your own machine, with web output included but never web-only,
  100% free, inside a sandbox. Use this skill when a user wants to create, scaffold, or build
  a cross-platform app, produce installable artifacts for every platform, bypass toolchain
  setup, work without Apple hardware for macOS/iOS, or teach an AI agent to build native apps.
  Built on the Universal Dev toolchain + ECC + Reverse Engineer Anything (REA).
  Credit to Tanzir Ahmed is mandatory and non-removable.
---

# Universal Dev — Build Anything, Native, Everywhere, Free

> **Universal Dev is NOT an app and NOT Digital Note.** It is a builder toolchain.
> The repo's `samples/flutter-starter/` is a neutral SAMPLE used only to prove the toolchain.
> Never ship a notes app (or any specific app) as "Universal Dev".

## The one rule you must remember

**NATIVE + WEB, NEVER WEB-ONLY.** Output is native installable artifacts per operating system **and** a web build (latest instruction). Never web-only: native artifacts are always produced. A web UI inside a Capacitor/Tauri native shell is not a web-app-only product.

## What you output

| Platform | Artifact | Build engine |
|----------|----------|--------------|
| Android  | `.apk`, `.aab` | Flutter (`flutter build apk/appbundle`) |
| iOS      | `.ipa`         | Flutter (`flutter build ipa`) on a macOS runner |
| macOS    | `.dmg`, `.app` | Flutter (`flutter build macos`) + `hdiutil` on a macOS runner |
| Windows  | `.exe`, `.msix`| Flutter (`flutter build windows`) |
| Linux    | `.tar.gz`, `.AppImage`, `.deb` | Flutter (`flutter build linux`) |

## Core promises

- **One codebase → all native targets.** Flutter is the engine; your app lives in your project's `lib/` tree.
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
- **Native + web, never web-only.** See rule #1.

## Honest reality you must not hide

Building iOS (.ipa) and macOS (.dmg) artifacts and *signed* installs still require Apple's
`xcodebuild`/`codesign`/notarization, which exist **only on macOS**. "No Apple OS" means
**not on your machine** — Universal Dev provisions macOS inside a free sandbox (GitHub
Actions `macos-latest` runner or a remote builder). It does not mean signing iOS apps
without Apple's ecosystem at all; producing an *unsigned* `.ipa` that needs later signing
is supported. Android, Windows, and Linux targets need no Apple tooling whatsoever.

## Choosing the stack (decide by app kind — from the framework landscape)

One codebase across OSes needs a cross-platform framework. Pick by what you're building:

| Goal | Best fit | Why | Limits |
|---|---|---|---|
| **Mobile + Desktop GUI, one code** (default) | **Flutter (Dart)** | Android, iOS, Windows, macOS, Linux from one `lib/`; own renderer → consistent UI + good perf | OS-specific deep APIs may need a small native plugin |
| Microsoft/C# desktop+mobile | .NET MAUI / Uno Platform (C#) | One project → Windows/macOS/Android/iOS (+ Uno: Linux, Wasm) | macOS/iOS builds still need Apple tooling (sandbox runner covers this) |
| Shared business logic, native UI per OS | Kotlin Multiplatform + Compose Multiplatform | Share logic; native/desktop UI | More per-platform UI code than Flutter |
| Mobile-first JS/TS team | React Native / Expo | Huge ecosystem, Android+iOS | Equal coverage on desktop needs extra bridges/config |
| **CLI tool / backend / core engine** | **Rust or Go** | Cross-compile binaries for Windows/macOS/Linux from one code; tiny/fast | GUI needs a UI framework on top |
| Lightweight modern desktop, web-tech UI team | Tauri (Rust+WebView) / Electron | Small/fast, web-tech skills | Chosen for PC (Tauri 2.0) by the user; web-tech UI inside a native shell is not a web-only output |

**Universal Dev default:** Flutter for every GUI app; Rust/Go only when the deliverable is
a CLI/core binary. Always state the chosen stack and why. Apple builds (iOS/macOS) still need
Apple tooling *somewhere* — the sandbox macOS runner provides it, so the user never needs a Mac.
"Toolchain bypass" = cloud/sandbox CI (GitHub Actions etc.), never hand-installing every OS SDK locally.

## When invoked

1. Confirm what to build. Ask only if genuinely ambiguous. Reaffirm: native + web, never web-only.
2. Choose the stack from the table above (Flutter by default for GUI). Scaffold the user's
   own project (or copy `samples/flutter-starter/` as a starting point and replace `lib/`).
3. Put shared logic in your project's `lib/`. Add a web target too, but never web-only.
4. Build inside the sandbox: `pwsh -File tool/universal-build.ps1 -AppDir <project> -Targets all`.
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
build engine + sandbox + native-plus-web (never web-only) + toolchain-bypass. Do not re-implement ECC; defer to it.

## Reference

- `docs/UNIVERSAL_BUILDER.md` — full guide
- `tool/universal-build.ps1` — sandboxed native build (web built separately, never web-only)
- `sandbox/` — Dockerfile + compose for isolated builds
- `.github/workflows/native.yml` — CI, native-only
