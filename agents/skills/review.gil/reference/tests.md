# Tests

## Scope

- Judge changed tests only, against [`../../dev/reference/surgical-laws.md`](../../dev/reference/surgical-laws.md); no stricter private rules.
- Blocking (Critical, Readiness No) only when no test in the diff can fail for the changed behaviour: missing, skipped, deleted, loosened so it cannot fail, or unable to fail.
- Other test findings never set Readiness No; landing and re-review follow `SKILL.md` Handoff.
- Low-value tests in files outside the diff are never findings, only `quality` Sweep candidates.

Probe, implementation read first: What bug does this catch? What bug in this diff still passes? Would it pass with the key branch deleted? Is the seam the narrowest public one?

## Flag

- Surgical-law breach, named.
- Mirrored suites: spec-only vs dual-ownership twin → `ruby-dev`.
- Vitest/DOM/OpenAPI/hook-tree patterns → `typescript-dev` `reference.md`.
- `AGENTS.md` golden-path bans and colocated-test rules.

## Output

Severity-ordered into `finish`: file:line, failed law or probe, stronger shape or seam. None → say so plus residual gaps.
