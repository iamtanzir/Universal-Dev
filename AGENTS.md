# AGENTS.md - standing rules for agents working in this repo

Universal Dev · Developer: Tanzir Ahmed (https://github.com/iamtanzir) · GPL-3.0.
Credit is mandatory and non-removable (see NOTICE, docs/CREDIT.md).
Support: https://www.supportkori.com/tanzirahmed

এই নিয়মগুলো মালিকের স্থায়ী নির্দেশ; প্রতিটা সেশনে মানতে হবে।

## Link review rule (owner, 2026-12-21)

Whenever the owner sends a link or URL, do not just acknowledge it. Examine it
and report what free solution could be added to this system:

1. **Open and read it** - use the browse/web tools, or fetch the raw source
   (README, docs, license file) through the repository hosting it.
2. **Extract what it actually offers** - features, APIs, supported platforms,
   license, limits, pricing, maintenance status. Facts from the page, never
   from memory.
3. **Judge honestly what can be adopted for free** here:
   - license compatible with GPL-3.0 and with the mandatory credit to Tanzir Ahmed?
   - fits the native + web output (never web-only) rule?
   - keeps sandbox + toolchain bypass + no-Apple-OS-on-your-machine?
   - real, maintained, and useful to this toolchain?
4. **Report a short table**: item -> adopt / optional / reject, with the reason.
   State the license and any limit.
5. **Never integrate unverified third-party code as core.** If uncertain, keep
   it optional and default-off, and say so. If it cannot be verified in this
   environment, say that instead of guessing.
6. If the owner says to keep it, record it in `.agent-space/DECISIONS.md` and
   wire it only after verification.

## Output rules

- Native + web, never web-only: web output is added; native artifacts are
  always produced.
- No Apple OS is required on the owner's machine: Apple targets run on the
  sandboxed macOS runner. Signed Apple installs still need Apple credentials.
- Sandbox + toolchain bypass: never tell the owner to install every OS SDK.
- 100% free toolchains and CI; paid services are rejected.

## Quality gates

- `tool/check-credit.ps1`, BOM check, `impeccable detect`, `ctest`,
  `npm test` (tool/svg-icons) must pass before "done".
- A claim without a command output or CI run id is not evidence.
- Keep `.agent-space/` current (STATE, ARTIFACTS, DECISIONS, HANDOFF).
