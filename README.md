# Universal Dev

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
- ❌ **No web apps.** No web/PWA/browser-extension output; no `web` target.
- ✅ **It is a factory / toolchain:** input any project or idea → plan + implement (e.g. with ECC) → build inside a sandbox with toolchain bypass → native artifacts for every OS.
- ✅ `templates/starter/` is only a neutral **sample** used to prove the toolchain works — it is not a product.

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

If `-AppDir` is omitted, `templates/starter/` (sample) is built. Artifact names come from the project's `pubspec.yaml` `name`. All artifacts land in `dist/`.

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
| Lightweight modern desktop, web-tech team | Tauri / Electron | Fast desktop apps from web skills | **Rejected by policy** — output is web-frontend based; user rule is *no web apps* |

**Default:** Flutter for every GUI app; Rust/Go only when the deliverable is a CLI/core binary.

**Reality on "100% toolchain bypass":** one codebase is possible, but iOS/macOS final build + signing + publishing still require Apple's tooling *somewhere*. Universal Dev bypasses the *local* pain with cloud/CI sandboxes (e.g. GitHub Actions `macos-latest`) — you never install every OS SDK on your own PC. Android, Windows, Linux need no Apple tooling at all.

## Teach any AI agent (Skill)

Drop `skills/universal-dev/SKILL.md` into any harness (ECC / OpenCode / Claude / Codex / Cursor). It teaches the agent: **build anything, native, every OS, no web, toolchain bypass, sandbox, no Apple-OS-on-your-machine, 100% free.**

Works with **ECC**: `npx ecc-universal install --target opencode --profile opencode`. **REA** (`reverse-engineer-anything`) lets you analyze a shipped app and **re-implement its behavior** natively — you may not copy someone else's copyrighted code or assets, and the credit requirement still holds.

## Repository layout

```
Universal-Dev/
├── skills/universal-dev/SKILL.md   ← AI-agent skill (builder rules)
├── tool/universal-build.ps1        ← native-only builder (no web target)
├── sandbox/                        ← Docker + compose (toolchain bypass)
├── templates/starter/              ← neutral SAMPLE template (not a product)
├── docs/UNIVERSAL_BUILDER.md       ← full guide
└── .github/workflows/native.yml    ← native-only CI (sample proof build)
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
