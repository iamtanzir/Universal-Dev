# Handoff

## Done
- Rebuilt Universal Dev as a builder toolchain: samples/ fixture, desktop/ Tauri
  UI, extension/ for all browsers, C/C++ sprt core with per-OS backends, sandbox,
  native-only + web workflows, SVG branding pipeline, Impeccable design system.
- Credit enforcement: GPL-3.0, NOTICE, CREDITS.json, CI credit check, UI and
  binary credit.
- QA: C core unit tests (tests/c/sprt_test.c + CTest), SVG pipeline checks
  (tool/svg-icons/test.mjs), wired into CI.
- Agent Space + Agent Harness discipline: .agent-space/, VERSION, versioned
  artifact names.

## Verified
- Native workflow run #33: all 11 jobs success on 7028a96.
- Release workflow run #20: all 7 jobs success incl. Publish on 7028a96.
- sprt_test cross-compiles with the Android NDK; SVG checks pass locally.
- YAML parses; no BOM; impeccable detect []; credit check passes.

## Not verified
- macOS/iOS/Windows/Linux window backends beyond the Android stub.
- Capacitor/Tauri actual app builds (scaffold + CLI check only).
- v2.0.0 release: tag run #19 failed (macOS cancelled) -> no release yet.

## Next move
1. Push this checkpoint.
2. Delete the v2.0.0 tag (never released) and re-create it on the verified commit.
3. Confirm the tag run publishes v2.0.0, then hash the assets into ARTIFACTS.md.
