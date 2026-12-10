# Universal Dev

<p align="center">
  <img src="branding/exports/store/readme-hero-1600x900.png" alt="Universal Dev" width="720">
</p>

**Universal Dev is not an app — it is a native app-builder toolchain.**

From any single codebase (any Flutter project), produce **native installables for every operating system**:

| Platform | Artifact |
|---|---|
| Android | `.apk`, `.aab` |
| iOS | `.ipa` |
| macOS | `.dmg` |
| Windows | `.exe` (in a zip) |
| Linux | `.tar.gz` |

> **Developer:** [Tanzir Ahmed](https://github.com/iamtanzir) ·
> **Support:** [☕ Support for Buying Coffee](https://www.supportkori.com/tanzirahmed)
> **License:** GNU General Public License v3 (GPL-3.0) — **credit "Tanzir Ahmed" is mandatory and non-removable** ([LICENSE](LICENSE), [NOTICE](NOTICE))

---

## ⚠️ Clear up front

- ❌ **This is not Digital Note.** Digital Note is a separate product/repo; none of its code is used here.
- ❌ **This is not a notes app.** A notes app was mistakenly shipped as the product in an earlier version; that has been removed.
- ✅ **Web output is included too** (latest instruction): native **and** web builds, **never web-only**. Native artifacts are always still produced.
- ✅ **It is a factory / toolchain:** input any project or idea → plan + implement (e.g. with ECC) → build inside a sandbox with toolchain bypass → native artifacts for every OS.
- ✅ `samples/flutter-starter/` is only a neutral **sample** used to prove the toolchain works — it is not a product.

## How it works

```
any idea / codebase / REA-derived spec
        ↓   plan + implement (AI agent, e.g. ECC)
your Flutter project (your code in lib/)
        ↓   tool/universal-build.ps1  (inside a sandbox)
Android .apk/.aab · Windows .exe · Linux · iOS .ipa · macOS .dmg
```

## Quick start

```powershell
# Build your own Flutter project, native only
pwsh -File tool\universal-build.ps1 -AppDir C:\path\to\your-flutter-project -Targets all

# Or prove the toolchain with the sample template
pwsh -File tool\universal-build.ps1 -Targets android
```

If `-AppDir` is omitted, `samples/flutter-starter/` (sample) is built. Artifact names come from the project's `pubspec.yaml` `name`. All artifacts land in `dist/`.

## C/C++ native core (optional lower layer)

A portable C/C++ runtime (`sprt`) that can sit under any engine: public umbrella
headers chain to the platform libc with `#include_next`, a `libc_wrapper` dispatcher,
a WASM allocator, and per-OS `core/` + `window/` backends.

```powershell
# hosted build (Android NDK, Linux, macOS, Windows, ...)
cmake -S . -B build -DSPRT_ENABLE_WINDOW=OFF
cmake --build build -j

# cross-compile every provisioned target + a WASM output (native still produced)
bash tool/universal-build-cc.sh . dist build
```

Cross toolchains live in `cmake/toolchains/` (clang per target, Emscripten, and a
`zig cc` driver). Apple targets still need macOS *somewhere* plus Apple
credentials for signed installs; the sandboxed `macos` runner provides it.

Verified locally on this machine: Android arm64 cross-compile (core and window
layer) with the umbrella-header chain resolving to the NDK sysroot headers.
Other targets are provisioned by the sandbox/CI.

## Sandbox (toolchain bypass + no Apple OS required)

- **Docker sandbox:** `sandbox/Dockerfile` auto-provisions Flutter + Android SDK/NDK + JDK + GTK. You install nothing by hand.
  ```powershell
  $env:PROJECT_DIR = "C:\path\to\your-flutter-project"
  docker compose -f sandbox/docker-compose.yml run --rm native-linux
  ```
- **CI sandbox:** `.github/workflows/native.yml` — on push, each target builds on its own isolated runner (Android / Windows / Linux / iOS / macOS). **You do not need Apple OS or a Mac on your machine** — Apple targets are built on a sandboxed macOS runner.
- Details: [sandbox/README.md](sandbox/README.md)

## Choosing the stack (by app kind)

One codebase across OSes needs a cross-platform framework; pick by goal, not habit:

| Goal | Best fit | Why | Limits |
|---|---|---|---|
| **Mobile + Desktop GUI, one code** (default) | **Flutter (Dart)** | Android, iOS, Windows, macOS, Linux from one `lib/`; own renderer → consistent UI + good perf | Deep OS-specific APIs may need a small native plugin |
| Microsoft / C# | .NET MAUI / Uno Platform | One C# project → desktop + mobile (Uno also Linux/Wasm) | Apple builds still need Apple tooling (sandbox runner covers it) |
| Shared logic, native UI per OS | Kotlin Multiplatform + Compose Multiplatform | Share business logic; native-feel UI | More per-platform UI work |
| JS/TS mobile-first | React Native / Expo | Large ecosystem, Android + iOS | Equal desktop coverage needs extra bridges |
| **CLI tool / backend / core engine** | **Rust or Go** | Cross-compile one code → Windows/macOS/Linux binaries; tiny + fast | GUI needs an extra UI framework |
| **Mobile (chosen)** | **Capacitor** | Native APK/IPA shell around a web UI | Produces native apps; **not a web-app output**; iOS still needs macOS *somewhere*; latest CLI needs Node 24. See [docs/ENGINES.md](docs/ENGINES.md) |
| **PC / desktop (chosen)** | **Tauri 2.0** | Fast native desktop (EXE/DMG/Linux) + Rust core, web-tech UI | Produces native apps; **not a web-app output**; needs Rust + native deps + macOS *somewhere* for .dmg. See [docs/ENGINES.md](docs/ENGINES.md) |

**Chosen engines:** **Capacitor (mobile)** + **Tauri 2.0 (PC)** are the inbuilt native frameworks for this toolchain; **Flutter** remains a verified fallback. Output is always **native + web, never web-only**; native artifacts are always produced. **Capacitor/Tauri produce native artifacts but wrap a web UI inside** — that is not a web-app output. (My earlier blanket *Tauri rejected* is overridden by your explicit choice; see [docs/ENGINES.md](docs/ENGINES.md).)

Rust/Go additionally for a CLI/core binary.

**Reality on "100% toolchain bypass":** one codebase is possible, but iOS/macOS final build + signing + publishing still require Apple's tooling *somewhere*. Universal Dev bypasses the *local* pain with cloud/CI sandboxes (e.g. GitHub Actions `macos-latest`) — you never install every OS SDK on your own PC. Android, Windows, Linux need no Apple tooling at all.

## Teach any AI agent (Skill)

Drop `skills/universal-dev/SKILL.md` into any harness (ECC / OpenCode / Claude / Codex / Cursor). It teaches the agent: **build anything, native + web (not web-only), every OS, toolchain bypass, sandbox, no Apple-OS-on-your-machine, 100% free.**

Also included: `skills/apk-decompilation/SKILL.md` — decompile an APK into readable Java/Smali (JADX, Apktool, dex2jar + JD-GUI), unpack hardened/packed builds, read manifest/permissions/resources and troubleshoot failed decompiles. `skills/decompiler-com/SKILL.md` covers the browser-only route (upload to decompiler.com, no install) with its size/privacy limits. For analysis of your own or authorized apps only.

Works with **ECC**: `npx ecc-universal install --target opencode --profile opencode`. **REA** (`reverse-engineer-anything`) lets you analyze a shipped app and **re-implement its behavior** natively — you may not copy someone else's copyrighted code or assets, and the credit requirement still holds.

## Repository layout

```
Universal-Dev/
├── skills/universal-dev/SKILL.md   ← AI-agent skill (builder rules)
├── skills/apk-decompilation/SKILL.md ← APK decompile/reverse-engineering skill
├── skills/decompiler-com/SKILL.md   ← online decompile (no local toolchain)
├── tool/universal-build.ps1        ← native builder (web is built separately, never web-only)
├── tool/universal-build-cc.sh      ← C/C++ core builder (cross targets + WASM)
├── sandbox/                        ← Docker + compose (toolchain bypass)
├── samples/flutter-starter/        ← neutral Flutter SAMPLE (not a product)
├── desktop/                        ← the tool's Tauri 2.0 UI shell
├── extension/                      ← browser extension (all browsers) + build.ps1
├── branding/universal-dev.svg      ← single SVG master → 76 icons/banners
├── CREDITS.json                    ← machine-readable credit
├── docs/EXTENSIONS.md             ← browser matrix + Safari conversion
├── docs/CREDIT.md                 ← how the credit is enforced
├── scripts/build-tauri.sh          ← per-OS Tauri bundles + named release assets
├── scripts/apple-keychain.sh       ← CI keychain import for Apple signing
├── docs/UNIVERSAL_BUILDER.md       ← toolchain guide
├── docs/APPLE_SIGNING.md           ← codesigning.guide + fastlane
├── docs/RELEASE.md                ← release pipeline + asset list
└── .github/workflows/
    ├── native.yml                 ← platform build matrix
    └── release.yml                ← all-platform builds → Release
```

## Honest limits

- Building Apple `.ipa` / `.dmg` requires macOS *somewhere* (Apple's `xcodebuild` / `codesign` exist only on macOS) — not on your machine, on a sandboxed macOS runner. You cannot synthesize macOS from a Linux host.
- **Signed** store installs need an Apple certificate; **unsigned** `.ipa` can be produced for free and signed later.
- "Any kind of app" means anything your Flutter code can express; it does not mean writing an OS kernel.
- 100% free = free toolchain + free CI minutes; Apple Developer fees / paid cloud-Mac minutes are not removed by Universal Dev.

## License

GNU General Public License v3 (GPL-3.0). © 2026 [Tanzir Ahmed](https://github.com/iamtanzir).

- **Copyleft:** derivatives must remain GPL-3.0; complete corresponding source must be offered.
- **Credit mandatory & non-removable:** keep `Copyright (C) 2026 Tanzir Ahmed` and **"Developed by Tanzir Ahmed (https://github.com/iamtanzir)"** in all copies, source and binary, and visible in any user-facing About/Credits screen.
- Full text: [LICENSE](LICENSE). Attribution + support: [NOTICE](NOTICE).
- **Support for Buying Coffee:** https://www.supportkori.com/tanzirahmed
