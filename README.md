# Universal Dev

**Universal Dev কোনো অ্যাপ না — এটা একটা native app-builder toolchain।**

একটা codebase (যেকোনো Flutter প্রজেক্ট) থেকে **সব OS-এ native installable** আউটপুট:

| Platform | Artifact |
|---|---|
| Android | `.apk`, `.aab` |
| iOS | `.ipa` |
| macOS | `.dmg` |
| Windows | `.exe` (zip-এ) |
| Linux | `.tar.gz` |

> **Developer:** [Tanzir Ahmed](https://github.com/iamtanzir) ·
> **Support:** [☕ Support for Buying Coffee](https://www.supportkori.com/tanzirahmed)
> **License:** GNU GPL v3 (GPL-3.0) — **ক্রেডিট "Tanzir Ahmed" বাধ্যতামূলক, অপরিবর্তনীয়** ([LICENSE](LICENSE), [NOTICE](NOTICE))

---

## ⚠️ আগে পরিষ্কার ধারণা

- ❌ **এটা Digital Note না।** Digital Note তার নিজের আলাদা প্রোডাক্ট/repo — এতে এর কোনো কোড নেই।
- ❌ **এটা কোনো notes অ্যাপ না।** আগের ভুল সংস্করণে একটা নোট অ্যাপকে প্রোডাক্ট বানানো হয়েছিল — সেটা সরিয়ে দেওয়া হয়েছে।
- ❌ **কোনো Web App না।** Web/PWA/browser-extension আউটপুট নেই, `web` টার্গেট নেই।
- ✅ **এটা একটা factory/toolchain:** ইনপুট যেকোনো প্রজেক্ট/idea → ECC দিয়ে plan+code → sandbox-এ toolchain bypass করে build → সব OS native artifact।
- ✅ `templates/starter/`-এর sample শুধু toolchain যাচাইয়ের প্রমাণ — প্রোডাক্ট নয়।

## কীভাবে কাজ করে

```
যেকোনো idea / codebase / REA spec
        ↓  ECC দিয়ে plan + implementation (AI agent)
তোমার Flutter প্রজেক্ট (lib/ তে তোমার কোড)
        ↓  tool/universal-build.ps1 (sandbox-এ)
Android .apk/.aab · Windows .exe · Linux · iOS .ipa · macOS .dmg
```

## দ্রুত শুরু

```powershell
# তোমার নিজের Flutter প্রজেক্ট build করো (native only)
pwsh -File tool\universal-build.ps1 -AppDir C:\path\to\your-flutter-project -Targets all

# অথবা sample template দিয়ে toolchain যাচাই করো
pwsh -File tool\universal-build.ps1 -Targets android
```

`-AppDir` না দিলে `templates/starter/` (sample) build হয়। Artifact-এর নাম প্রজেক্টের `pubspec.yaml` name থেকে আসে। সব artifact `dist/`-এ পড়ে।

## Sandbox (toolchain bypass + Apple ছাড়া)

- **Docker sandbox:** `sandbox/Dockerfile` Flutter + Android SDK/NDK + JDK + GTK অটো-provision করে। তোমাকে হাতে কিছু install করতে হয় না।
  ```powershell
  $env:PROJECT_DIR = "C:\path\to\your-flutter-project"
  docker compose -f sandbox/docker-compose.yml run --rm native-linux
  ```
- **CI sandbox:** `.github/workflows/native.yml` — push করলেই আলাদা isolated runner-এ Android/Windows/Linux/iOS/macOS build হয়। **তোমার নিজের মেশিনে Apple OS/Mac লাগে না** — Apple target sandboxed macOS runner-এ বানানো হয়।
- বিস্তারিত: [sandbox/README.md](sandbox/README.md)

## যেকোনো AI agent-কে শেখাও (Skill)

`skills/universal-dev/SKILL.md` যেকোনো harness-এ (ECC / OpenCode / Claude / Codex / Cursor) ড্রপ করো। এটা agent-কে শেখায়: **যেকোনো software native বানাও, সব OS, no web, toolchain bypass, sandbox, Apple-OS-local ছাড়া, 100% free।**

ECC-এর সাথে কাজ করে: `npx ecc-universal install --target opencode --profile opencode`। REA (reverse-engineer-anything) দিয়ে shipped app বিশ্লেষণ করে **behavior re-implement** করা যায় — অন্যের copyrighted code/asset কপি করা যাবে না।

## Repository layout

```
Universal-Dev/
├── skills/universal-dev/SKILL.md   ← AI agent skill (builder-এর নিয়ম)
├── tool/universal-build.ps1        ← native-only builder (web target নেই)
├── sandbox/                        ← Docker + compose (toolchain bypass)
├── templates/starter/              ← neutral SAMPLE template (প্রোডাক্ট না)
├── docs/UNIVERSAL_BUILDER.md       ← সম্পূর্ণ গাইড
└── .github/workflows/native.yml    ← native-only CI (sample proof build)
```

## সৎ সীমা

- Apple `.ipa`/`.dmg` বানাতে macOS *somewhere* লাগে (Apple-এর `xcodebuild`/`codesign` শুধু macOS-এ) — তোমার মেশিনে না, sandboxed macOS runner-এ। Linux থেকে macOS synthesize করা যায় না।
- **Signed** store install-এর জন্য Apple cert লাগে; unsigned `.ipa` free-তে বানানো যায়।
- "যেকোনো ধরনের অ্যাপ" মানে যা তোমার Flutter কোডে express করা যায়; OS kernel লেখা হয় না।
- 100% free = free toolchain + free CI minutes; Apple Developer fee / paid cloud Mac Universal Dev সরাতে পারে না।

## লাইসেন্স

GPL-3.0 © 2026 [Tanzir Ahmed](https://github.com/iamtanzir) — ক্রেডিট বাধ্যতামূলক। বিস্তারিত: [LICENSE](LICENSE) ও [NOTICE](NOTICE)।
