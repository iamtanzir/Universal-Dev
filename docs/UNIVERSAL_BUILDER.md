# Universal Dev — Universal App Builder Toolchain

> **Universal Dev is NOT an app and NOT Digital Note.** It is a builder toolchain.
> The repo's `samples/flutter-starter/` is a neutral SAMPLE used only to prove the toolchain.
> Never ship a notes app (or any specific app) as "Universal Dev".

> **One codebase → every operating system, as NATIVE installable apps.**
> Native + web, never web-only. No per-platform rewrite. No paid services. **Toolchain bypass.** Sandboxed.

This document is the canonical description of Universal Dev as a **universal app-builder toolchain**,
and it doubles as a ready-to-use **skill for any AI agent** (ECC, OpenCode, Claude, Codex, Cursor…).

---

## 1. The promise (and what's honestly impossible)

| You want… | Universal Dev gives you… | Catch |
|---|---|---|
| Build **any** kind of software | Flutter native engine; your project's `lib/`; all platforms | Must be expressible in Flutter/your code; web is added, not web-only |
| Web output too | native artifacts **and** a web build (latest instruction) | Never web-only: native artifacts are always produced |
| No Apple OS on my machine | Apple targets built in a sandboxed **macOS** runner (free CI) | Apple's `xcodebuild`/`codesign` exist only on macOS *somewhere*; you don't need it *locally* |
| **Toolchain bypass** | sandbox auto-provisions SDK/NDK/MSVC/GTK/Gradle | first run downloads toolchain inside sandbox |
| iOS without Apple Developer | **unsigned** `.ipa` produced; signing optional | signed installs still need an Apple cert, not Universal Dev's fault |
| **100% free** | free toolchains + free CI minutes | cloud runner free tiers are not infinite |
| **Sandbox** | every build isolated; nothing touches host except `dist/` | — |
| Teach any AI agent | `skills/universal-dev/SKILL.md` (ECC-style) | — |

**Native + web, never web-only.** Web output is included (latest instruction), but a web-only product is never produced: native artifacts are always built.

---

## 2. Architecture

```
                 ┌─────────────────────────────────────────────┐
   one codebase  │              your project's lib/              │
   (Flutter)  →  │   screens · widgets · services · models      │
                 └───────────────┬─────────────────────────────┘
                                 │  flutter build <target>   (native only)
        ┌────────────────────────┼────────────────────────────┐
        ▼                        ▼                            ▼
 ┌────────────┐          ┌────────────┐              ┌────────────────┐
 │  SANDBOX   │          │  SANDBOX   │              │     SANDBOX    │
 │  Linux/Dkr │          │   Windows  │              │     macOS      │  (CI runner)
 │ →.apk .aab │          │  →.exe     │              │ →.ipa .dmg.app │
 │ →.tar.gz   │          │            │              │                │
 └────────────┘          └────────────┘              └────────────────┘
        │                        │                            │
        └────────────────────────┴──────────┬─────────────────┘
                                            ▼  dist/  (native artifacts only)
```

Engine = **Flutter** by default (CLI/core → Rust/Go, see §2.5). Web target included, never web-only. No Electron-as-product. No per-OS source forks.

### 2.5 Choosing the framework (by app kind)

One codebase across OSes needs a cross-platform framework; pick by goal, not habit:

| Goal | Best fit | Why | Limits |
|---|---|---|---|
| Mobile + Desktop GUI together | **Flutter** | Android/iOS/Windows/macOS/Linux from one `lib/`; own renderer, consistent UI, good perf | Deep OS APIs may need a small native plugin |
| C#/.NET shops | .NET MAUI / Uno Platform | One C# project → desktop+mobile (Uno also Linux/Wasm) | Apple builds still need Apple tooling (sandbox runner) |
| Shared logic, per-OS UI | Kotlin Multiplatform + Compose | Share business logic, native-feel UI | More per-platform UI work |
| JS/TS mobile-first | React Native / Expo | Big ecosystem, Android/iOS | Equal desktop coverage needs extra bridges |
| CLI / backend / core engine | **Rust or Go** | Cross-compile one code → Windows/macOS/Linux binaries | GUI needs an extra UI framework |
| Always-on desktop, web-tech team | Tauri / Electron | Desktop apps fast from web skills | Chosen for PC (Tauri 2.0); a web UI inside a native shell is not a web-only output |

Reality check on "100% toolchain bypass": code can be one codebase, but iOS/macOS final
build + signing/publishing still require Apple's tooling somewhere. Universal Dev bypasses
the *local* pain via cloud/CI sandboxes (GitHub Actions etc.) — you never install every OS
SDK on your own PC. This is the honest version of the attached framework comparison.

---

## 3. Toolchain bypass (don't make users install anything)

Inside the sandbox, Universal Dev provisions what's needed. Never reply "install X first."

| Toolchain | Bypassed by |
|---|---|
| Flutter SDK | sandbox image / `flutter-action` |
| Android SDK + NDK + Gradle | `sdkmanager`, auto license accept, inside sandbox |
| JDK | Temurin inside sandbox |
| Xcode + CocoaPods | sandboxed **macOS** runner |
| Visual Studio MSVC | quiet `vs_BuildTools.exe` inside sandbox |
| GTK3 + CMake + Ninja + clang | `apt-get` inside sandbox |
| `pub` packages | `flutter pub get` inside sandbox |

---

## 4. Sandbox

Two interchangeable sandboxes; outputs always land in `dist/`.

### 4.1 Docker sandbox (local, no Apple OS)

```powershell
$env:PROJECT_DIR = "C:\path\to\your\flutter\project"   # omit -> sample template
docker compose -f sandbox/docker-compose.yml run --rm native-linux
```

Apple targets cannot run in a Linux container; they run in a **macOS sandbox** (CI runner).
See `sandbox/README.md`.

### 4.2 CI sandbox (recommended)

`.github/workflows/native.yml` spawns one isolated runner per platform
(`ubuntu`, `windows`, `macos`). No web job. No extension job. Artifacts bundled from `dist/`.

---

## 5. Native-only build script

```powershell
# native outputs (+ web separately, never web-only). -AppDir = YOUR project (default: sample template)
pwsh -File tool\universal-build.ps1 -AppDir C:\path\to\your\project -Targets all
pwsh -File tool\universal-build.ps1 -Targets android        # sample template proof build
```

`universal-build.ps1` **never** invokes `flutter build web`. See `tool/universal-build.ps1`.

---

## 6. ECC integration (use ECC, don't re-implement it)

```powershell
npx ecc-universal install --target opencode --profile developer
```

- ECC = agentic engineering toolkit (skills, agents, hooks, Plan Canvas, Unified Memory, AgentShield).
- Universal Dev = native build engine + sandbox + no-web + toolchain-bypass.
- Use ECC skills for planning/quality; use Universal Dev for producing native binaries.
- `delivery-gate`, `verification-loop`, `git-workflow`, `tdd-workflow`, `security`… are ECC's; don't duplicate.

---

## 7. REA / Reverse Engineer Anything

For "clone this app" or "build something like this shipped binary", use the **reverse-engineer-anything**
skill (REA) to analyze a shipped binary/app/package, extract feature + behavior, then **re-implement
natively** in your project's `lib/`. **Re-implementing observed behavior ≠ copying copyrighted code/assets.**
Credit must stay with original authors; don't extract proprietary assets. REA is skipped for ordinary
source-repository analysis.

---

## 8. "anything creation" → native

Whatever kind of software (notes, editor, dashboard, tool, game logic, CLI front-end, sensor UI…),
produce it as **native apps** for all OSes. The product is never "a web app." If a feature needs
a network service, the service is a backend; the *app* is still native.

---

## 9. Skill for any AI agent

Drop `skills/universal-dev/SKILL.md` into any harness (ECC, OpenCode, Claude, Codex, Cursor).
It instructs the agent: **build anything, native, all OSes, no web, no Apple-OS-local, sandbox,
toolchain bypass, 100% free, remember ECC + REA.**

---

## 10. What stays excluded

- ❌ Web-only output (web is included, native always also produced)
- ❌ Browser-extension-only apps
- ❌ Per-platform separate codebases
- ❌ Requiring a local Apple Mac for you (a sandboxed macOS *runner* is used instead)
- ❌ Paid services / license keys

---

Developer credit "**Tanzir Ahmed**" (https://github.com/iamtanzir) is mandatory and non-removable.
Support: https://www.supportkori.com/tanzirahmed
