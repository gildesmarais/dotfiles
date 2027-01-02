# Tests

## Scope

- Judge changed tests only, against [`../../dev/reference/surgical-laws.md`](../../dev/reference/surgical-laws.md); no stricter private rules.
- Blocking (Critical, Readiness No) only: a changed test that cannot fail for the behaviour the diff changed.
- Other test findings: Important or lower, Readiness at most Conditional; it lands, findings go to the next slice, no re-review.
- Low-value tests in files outside the diff are never findings, only `quality` Sweep candidates.

Probe, implementation read first: What bug does this catch? What bug in this diff still passes? Would it pass with the key production branch deleted? Is the seam the narrowest public one?

## Flag

- Surgical-law breaches, naming the law.
- `sleep`/polling loops instead of explicit async contracts.
- Stores hardcoding system-dir singletons (no temp-dir isolation).
- Private-surface reach, manually invoked captured callbacks/hooks, broad global stubs over narrow fakes.
- Happy-path-only specs when the diff changed error, fallback, or security handling; multi-step flows: a case per earlier-step failure and failed side effect, shown as error, never as success.
- Fixtures creating impossible states or bypassing validation; frozen time/random/order/concurrency that drops the real contract.
- Lifecycle/race fixes never replaying the broken storage or unhydrated-cache state.
- One-sided dual-runtime encode checks → shared vectors.
- Per-feature parse copies beside a shared envelope characterization.
- Mirrored suites: spec-only vs dual-ownership twin → `ruby-dev`.
- Vitest/DOM/OpenAPI/hook-tree patterns → `typescript-dev` `reference.md`.
- `AGENTS.md` golden-path bans and colocated-test rules.

## Output

Severity-ordered into `finish`: file:line, failed law or probe, stronger shape or seam. None → say so plus residual gaps.
