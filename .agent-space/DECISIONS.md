# Decisions

Append-only. New entries supersede old ones; never rewrite history.

## 2026-12-10 - License: GPL-3.0 with mandatory attribution

Decision: GPL-3.0 (canonical text in LICENSE) plus a non-removable credit
"Developed by Tanzir Ahmed (https://github.com/iamtanzir)" in NOTICE.
Why: owner's instruction; GitHub detects `gpl-3.0`.
Rejected: MIT (owner chose GPLv3; pure MIT would not make credit mandatory).

## 2026-12-10 - Engines: Capacitor (mobile) + Tauri 2.0 (PC), Flutter fallback

Decision: inbuilt Capacitor (mobile) + Tauri 2.0 (PC); Flutter verified fallback;
optional C/C++ `sprt` core.
Why: owner's choice; all produce native artifacts.
Rejected: web-only output (owner rule), Tauri-as-web-app framing.

## 2026-12-10 - Output policy: native + web, never web-only

Decision: web output is included but native artifacts are always produced.
Why: owner reversed the earlier no-web rule while keeping native output.
Rejected: web-only, native-only.

## 2026-12-10 - SVG-first branding

Decision: one structured SVG master (branding/universal-dev.svg) generates every
icon/banner at exact size via tool/svg-icons/render.mjs.
Why: deterministic, no upscaling, single source.
Rejected: per-platform hand-drawn icons.

## 2026-12-10 - Impeccable design workflow

Decision: project-scoped Impeccable install, PRODUCT.md + DESIGN.md, detector as a
CI gate.
Why: mechanical slop/quality gate and a documented design system.
Rejected: ad-hoc UI reviews.

## 2026-12-21 - Agent Space + Agent Harness discipline adopted

Decision: maintain `.agent-space/` (STATE, ARTIFACTS, DECISIONS, HANDOFF) and a
`VERSION` file; every claim points to evidence; artifacts are versioned.
Why: durable memory across sessions and mechanically checkable "done".
Rejected: chat-only memory; commit-hash artifact names.

## 2026-12-21 - Re-point v2.0.0 tag (supersedes nothing; clarifies)

Decision: the v2.0.0 tag created at 317ac79 was deleted and re-created on the
verified commit, because its release run #19 failed and NO v2.0.0 release was
ever published. Re-pointing an unpublished tag is allowed; a published version is
never overwritten.
Why: the first tagged commit predates VERSION and versioned artifact names.
Rejected: publishing v2.0.0 from the old tag (wrong asset names); bumping to
v2.0.1 for no release-worthy change.
Outcome: v2.0.0 published from tag run #22 (all 7 jobs success).

## 2026-12-21 - Link review rule (standing)

Decision: whenever the owner sends a link or URL, fetch and read it, extract
what it actually offers (features, license, limits, pricing), and reply with a
short adopt/optional/reject table for what can be added FOR FREE to this system.
Unverified third-party code is never integrated as core; if the owner says keep
it, it is recorded here and wired only after verification.
Why: owner's standing instruction; avoids silent fetching or vague summaries.
Rejected: acknowledging links without review; storing third-party product URLs
in the repo; copying code/assets/branding (patterns only).
Reference: repo AGENTS.md.

