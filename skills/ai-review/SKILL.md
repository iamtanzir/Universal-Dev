---
name: ai-review
description: >-
  Self-hosted, model-agnostic AI code review for pull requests. Use when
  reviewing a PR/diff, setting review rules, wiring a review bot into CI, or
  deciding whether an external review service is worth adopting.
---

# AI code review (self-hosted, model-agnostic)

Patterns distilled from open-source AI PR-review tools (e.g. the
AGPL-licensed Kodus AI). Adopt the *approach*; do not vendor code whose
license is unverified.

## Model

- **Bring your own key (BYOK).** Any OpenAI-compatible endpoint: Claude, GPT,
  Gemini, Llama, local models. No markup on model cost.
- **Rules in plain language.** Teams write review rules ("no secrets in logs",
  "public functions need docs") scoped to org / repo / path.
- **Context-aware.** Feed the diff plus surrounding code, not only the patch.
- **Privacy.** Self-hosted, no training on your code, telemetry opt-out.

## Workflow

1. Trigger on PR open/sync or `workflow_dispatch`.
2. Collect the diff (`git diff origin/main...HEAD`) and changed-file context.
3. Load rules for the repo/path.
4. Ask the model for **structured findings**: file, line, severity,
   category, message, suggested fix.
5. Post as a review comment; never auto-merge.
6. Gate on severity if the team wants (e.g. fail on `blocker`).

## Honest limits

- A review is a **review aid**, not a guarantee.
- Model output can be wrong; a human still approves.
- External services have their own licenses and data policies: verify before
  adopting. This skill is documentation only; nothing external is bundled.

## Minimal local use

```bash
git diff origin/main...HEAD > pr.diff
# then send pr.diff + rules to your chosen model via its CLI/API
```
