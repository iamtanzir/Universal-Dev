# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

Universal Dev's own interfaces (the desktop shell and the browser extension)
are web UIs inside native packages. The toolchain's *outputs* are native apps
for Android, iOS, macOS, Windows and Linux, plus web builds — never web-only.

## Users

- **Developers building cross-platform apps** (`[inferred]`): solo and small-team
  builders who want one codebase to produce installable artifacts for every OS
  without owning a Mac or installing every OS toolchain locally.
- **AI coding agents** (`[inferred]`): the toolchain ships a skill
  (`skills/universal-dev/SKILL.md`) so an agent can plan, implement, and build
  apps on the user's behalf inside a sandbox.

Primary situation: a developer (often the maintainer, Tanzir Ahmed) with one
idea or an existing Flutter/web project who needs native artifacts for all
operating systems in one pass, free, offline-first where possible.

## Product Purpose

Universal Dev is a **native app-builder toolchain**, not an app. It takes any
Flutter project (or a C/C++ core) and produces native installables —
Android `.apk`/`.aab`, iOS `.ipa`, macOS `.dmg`, Windows `.exe`, Linux — plus
web/WASM builds, with the toolchain provisioned automatically in a sandbox.

Success means: a developer points the builder at a project and receives
working native artifacts for every platform, without installing Xcode, the
Android SDK, MSVC, or a Mac. **Digital Note is a separate product and is not
part of Universal Dev.**

## Positioning

The differentiator is the combination, not any single piece:

- **Toolchain bypass in a sandbox** — SDKs, NDK, MSVC, Xcode-runner, Rust and GTK
  are provisioned by the Docker/CI sandbox, never installed on the user's machine.
- **No Apple OS on your machine** — Apple targets are built on a sandboxed macOS
  runner; signed installs still need Apple credentials (Apple's rule, stated honestly).
- **Many engines, one entrypoint** — Capacitor (mobile) + Tauri 2.0 (PC) inbuilt,
  Flutter as the verified fallback, and an optional portable C/C++ runtime.
- **Native + web, never web-only** — web output is included, native artifacts are
  always still produced.
- **100% free** — free toolchains and free CI minutes only; no paid services.

## Operating Context

- Builds run in Docker (`sandbox/`) or CI (`.github/workflows/native.yml`,
  `release.yml`); source is mounted read-only, artifacts land in `dist/`.
- Plans and implementation are expected to use **ECC** (`ecc-universal`) for
  skills/agents/hooks/memory, and **REA (reverse-engineer-anything)** to
  re-implement observed behavior from shipped apps — never copying copyrighted
  code or assets.
- Apple signing/notarization uses fastlane match and the codesigning.guide
  model (`docs/APPLE_SIGNING.md`); secrets live in CI, never in git.
- Everything is offline-first; the toolchain emits an app that works without a server.

## Capabilities and Constraints

- Engines: Capacitor (mobile), Tauri 2.0 (desktop), Flutter (fallback), optional
  C/C++ `sprt` core with per-OS `core/` and `window/` backends.
- Cross toolchains: clang/zig `-target`, sysroots, per-target CMake toolchains,
  `#include_next` umbrella headers with `-idirafter`.
- Apple `.ipa`/`.dmg` and signed installs require macOS *somewhere* (sandboxed
  runner) and, for signed builds, Apple credentials. Unsigned artifacts are free.
- Capacitor's latest CLI requires Node ≥ 24; Tauri needs Rust and native deps.
  The sandbox/CI provisions these.
- Browser extension packages are built for Chromium (Chrome, Edge, Brave, Opera,
  Vivaldi, Arc), Firefox, and Safari (via the Xcode converter on macOS).

## Brand Commitments

- Name: **Universal Dev**. Mark: `<U/>` in an indigo→violet squircle
  (`branding/universal-dev.svg`, the single SVG source for every icon/banner).
- Voice: direct and honest — limits are stated, unverified things are labelled.
- Identity assets (logo, banners, icons) are generated, never hand-edited per size.

## Evidence on Hand

- Verified in CI: both workflows fully green (all platforms, extension, bundle),
  including a published GitHub Release with checksummed assets.
- `samples/flutter-starter/` and `desktop/` are working sample/tool shells used
  as proof builds (explicitly **not products**).
- No testimonials, customers, benchmarks, or pricing claims exist; future work
  must not fabricate any.

## Product Principles

1. **Output is native + web, never web-only.** Web is added; native artifacts are always produced.
2. **The sandbox does the installing.** If a toolchain is missing, provision it in the sandbox/CI — never tell the user to install every OS SDK.
3. **Honest limits.** Apple signing, Node 24, and CI free tiers are stated plainly; unverified integrations stay optional and unclaimed.
4. **One codebase, every OS.** The same source produces every artifact; per-OS code is glue, not forks.
5. **Free is a feature.** No paid services, no license keys, no account required to build.

## Accessibility & Inclusion

- Interfaces follow system dark/light preference (`prefers-color-scheme`).
- Bengali text must render correctly (the desktop stack includes
  "Noto Sans Bengali"); UI copy is English-primary with Bengali support.

---

_Inferred facts are marked `[inferred]`. This record was written from the
repository during an autonomous init run; re-run `/impeccable init` to confirm
or correct the inferred fields interactively._
