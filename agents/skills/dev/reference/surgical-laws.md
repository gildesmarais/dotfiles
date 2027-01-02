# Surgical laws

Load on tests, dual delivery paths, acceptance, bulk data, version bumps.

- Test flight height: integration first, cheapest real layer (real transport, claimed-format fixtures); units only for domain math, never via a god orchestrator or UI host; kitchen-sink suites split by tier; fakes keep the real contract; UI tests golden paths. Test friction diagnoses a seam defect.
- Introducing or widening a dual delivery path for one derived fact → discriminating parity (or failure-matrix) test before cutover.
- File-writer tests diff raw contents of real-file copies before and after, including what must stay unchanged.
- Acceptance names observable outcomes, not internal field inventories.
- Claims about imported data (newest, complete) come from its mtimes and cell values, not names; derive gaps from rows and say so.
- Dry-run a bulk prune, merge, or rewrite; list what it destroys: emptied containers, chained merge targets, case-colliding names; verify after.
- A version bump includes its release notes' migrations.

## Test rules

Self-check and cover each new or changed test:

- **Independent:** known outputs from controlled inputs, never the formula recomputed; config/reference values read from source or pinned in-test, never hard-coded; setup survives config changes.
- **Can fail:** fail when the expected raise is absent; no asserts in may-not-run loops or branches, always-empty-id queries, constant asserts, or mocking the unit under test; stubs never reimplement logic; assert outcomes, not calls; one assert discriminates the likely bug.
- **No copy asserts:** copy, markup, CSS, translations, messages, snapshot shape, config-as-literal, framework behaviour, unless a contract (API schema, DB constraint, a11y, public API).
- **Never weaken red:** find the cause; never skip, delete, loosen, or comment it out.
- **No tautology:** restating a collaborator's return, or another layer's scenario without a discriminating difference, is no test; keep one authoritative layer; one smoke is the only allowed duplicate.
- **Honest isolation:** explicit async contracts, not `sleep`/polling; temp dirs, not system-dir singletons; public surface, not invoked captured callbacks/hooks; narrow fakes, not broad global stubs; fixtures only in valid states; frozen time/random/order/concurrency keeps the real contract.
- **Failure paths:** changed error, fallback, or security handling gets a case per earlier-step terminal failure and failed side effect, showing the error over later-step state, never success; lifecycle/race fixes replay the broken storage or unhydrated cache.
- **Shared vectors:** dual-runtime encoding checks both runtimes against one fixture set; parsing reuses one envelope characterization, no per-feature copies.
