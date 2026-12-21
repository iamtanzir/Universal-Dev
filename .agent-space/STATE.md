# State

Updated: 2026-12-21

Objective: Universal Dev is a native + web app-builder toolchain (never web-only),
shipped under GPL-3.0 with a mandatory, non-removable credit to Tanzir Ahmed,
built and verified with the Agent Space + Agent Harness discipline.

Status:
- 7028a96 is fully green: native run #33 (all jobs), release run #20 (all jobs incl. Publish).
- v2.0.0 tag was pushed at 317ac79; its release run #19 failed (macOS Tauri job
  cancelled by the runner pool) -> NO v2.0.0 release exists.
- The only published release is native-48299815853-1.

Next move:
1. Commit this checkpoint, confirm CI green.
2. Re-point v2.0.0 to the verified commit (delete + re-create the tag; it was
   never released) and push, so the versioned-asset release actually publishes.
3. Hash the published assets into ARTIFACTS.md.

Blockers: none (macOS runner scarcity is a known environmental limit).

Gates (definition of done):
- [x] credit check (tool/check-credit.ps1)
- [x] BOM check
- [x] impeccable detect = []
- [x] SVG pipeline checks (npm test)
- [x] CTest green on CI (run #33, ubuntu/windows)
- [x] CI run green on 7028a96
