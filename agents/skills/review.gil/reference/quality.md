# Quality

Merge-prep on the current branch (not feature delivery). Phase 0 supersedes `SKILL.md` Shared prep. Flight-height → [`../../dev/reference/surgical-laws.md`](../../dev/reference/surgical-laws.md). Legacy → [`legacy.md`](legacy.md).

## Phase 0 — Bootstrap (read-only)

- Read `AGENTS.md`, `CONTRIBUTING.md`, CI workflows.
- Gate recipe (first match wins): `Makefile` (`lint`/`lintfix`/`test`/`ready`/`check`/`ci`) → manifest scripts → CI job commands. Version-manager wrappers only when documented.
- Test stack, whether coverage is configured, `<srcRoot>`, `<testRoot>`, globs.
- Base: `BASE="$(git merge-base HEAD main 2>/dev/null || git merge-base HEAD master 2>/dev/null || git merge-base HEAD origin/HEAD)"`.

## Phase 1 — Audit (read-only)

Apply the `legacy.md` Find table (always). Verify smells by grep/read:

| Smell          | Look for                                                                           |
| -------------- | ---------------------------------------------------------------------------------- |
| God file       | Over LOC threshold (`AGENTS.md`, else 400) mixing orchestration + logic + I/O      |
| DRY            | Third+ copy of a handler/hook/factory/queue/cache pattern                          |
| Stability      | Unstable inline config in callback deps; per-item factories in hot paths           |
| Layer breach   | Presentation importing service/data layer                                          |
| Hot path       | Per-row fetch, inline object creation in list renderers                            |
| Untested logic | Branching helpers with no unit tests; 0%-coverage touched files (if tooling exists) |
| Invariants     | Project-documented ones                                                            |

Recipes: `rg "eslint-disable|# noqa|allow\\(" <srcRoot>`; `rg "@deprecated|DEPRECATED|Obsolete|obsolete|backward compat|during refactor" <srcRoot>`.

Output: findings table **P0** correctness/sync, **P1** large untested logic, **P2** DRY/KISS + commit themes.

**Scope gate:** in-scope = `git diff --name-only "$BASE"..HEAD` plus importers, same-pattern files, one-hop orchestrators. Ask before cross-module decomposition, >2 hops, or abstractions not in the audit.

## Phase 2 — Plan

Plan first unless "just do it": commit stack in dependency order; per commit files + boy-scout items + named tests; out-of-scope list; success = gate green.

- Order: extract pure utils + tests → refactor consumers → unify factories → slim UI/models → test hygiene → last `chore(test): raise coverage thresholds` (skip without coverage tooling).
- Craft recipes → `surgical-laws.md` (+ lang packs).
- Dead compat: delete, no shims (stop only if the user required backward compatibility).
- Commits: `refactor` / `test` / `chore` only (no `feat`); `type(scope): why`, body names the locking test.

## Phase 3 — Execute

Stacked commits when ≥2 independent themes. Per commit: smallest behavior-preserving refactor → tests lock behavior → lintfix touched paths → commit.

- Gate failure mid-stack: fix forward; earlier-commit belonging → `git commit --fixup=<sha>`.
- ≥3 commits: prefer a small/mid-tier background subagent if available; parent verifies final gates.
- Never lower coverage thresholds without approval; threshold changes only in the final `chore(test)`.

## Phase 4 — Verify

Run the gate recipe. Coverage failure → targeted tests in a separate `chore(test)`. P0/P1 remaining → list for re-invoke; no second pass in-session.

Structural dual homes / layer inversion → name `architecture` branches; CSS/token DRY → `css-cleaner`.

## Sweep

On "sweep tests in <path>": Phase 0 only, scope that path; one Hand per disjoint test dir, each in its own worktree, else serial; ≤10 deletes; targeted runs.

1. **Inventory:** each test, what it pins.
2. **Classify** per surgical-laws: keep/rewrite/merge/delete.
3. **Prove:** copy/markup asserts, framework behaviour, and collaborator-return restatements delete unproved; any other delete/merge needs a kept test failing on the broken branch, else rewrite; revert.
4. **Assure value:** re-break each, confirm failure, revert; gate green; count, runtime before/after.
5. **Deliver:** PR per test target, `test(...)` commits; body lists deletes, each proved one with its covering test.
