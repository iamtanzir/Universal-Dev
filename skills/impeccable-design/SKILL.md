---
name: impeccable-design
description: >-
  Design quality workflow for Universal Dev interfaces using the Impeccable
  skill set (installed in .opencode/skills/impeccable). Use when designing,
  redesigning, critiquing, auditing, polishing or hardening any frontend
  surface in this repo: the desktop shell (desktop/www), the browser
  extension popup (extension/), banners and brand assets (branding/), or
  new screens in sample apps. Covers PRODUCT.md/DESIGN.md context, the
  deterministic detector gate, and the critique/audit loop.
---

# Impeccable design workflow (this repo)

Impeccable (Apache-2.0, https://github.com/pbakaus/impeccable,
https://impeccable.style/) is installed at project scope:

```bash
npx impeccable install -y --project --providers=opencode   # .opencode/skills/impeccable
```

## Context files (read first)

- `PRODUCT.md` — who the toolchain is for, principles, constraints.
- `DESIGN.md` — tokens + rules extracted from the real UI (normative).
- `.impeccable/design.json` — sidecar (tonal ramps, component snippets).
- `.impeccable/config.json` — detector ignores with reasons.

Refresh after major UI changes:

```
/impeccable init       # PRODUCT.md (interview or inferred, labelled)
/impeccable document   # DESIGN.md + sidecar regenerated from code
```

## Commands

| Task | Command |
|---|---|
| Mechanical slop/quality scan (CI gate) | `npx impeccable detect desktop/www/index.html extension/popup.html extension/popup.css` |
| Scored UX review | `/impeccable critique <target>` |
| Technical audit (a11y, perf, responsive) | `/impeccable audit <target>` |
| Browser variant iteration (local dev only) | `/impeccable live` |

## Gate rule

CI `release.yml` core job runs the credit check, BOM check and the detector.
A detector finding must be **fixed** or recorded as an ignore with a reason:

```bash
npx impeccable ignores add-value <rule> "*" --file "<glob>" --reason "<why>"
```

Never weaken the design system to silence a finding (e.g. adding off-ramp
sizes). If a size is intentional, document it in `DESIGN.md` instead.

## Hard rules for this repo

- Output is **native + web, never web-only** (design work included).
- Indigo is the one voice; the gradient stays in the mark/banners (DESIGN.md).
- No webfonts. System stack incl. "Noto Sans Bengali".
- Credit to Tanzir Ahmed stays in every surface (see NOTICE, docs/CREDIT.md).
- Never ship a notes app or Digital Note as "Universal Dev".
- Detector clean (`[]`) before commit. Verify visually at shipping sizes
  (799px is not verified by the detector).
