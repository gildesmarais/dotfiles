---
name: dev
description: >-
  Build entry: classify, route language packs, phase commits. Use for implement,
  fix, feature, code change, implementation or phased plan, optimize, hot
  path, profile.
disable-model-invocation: false
---

# Dev

Single Build entry. Repo `AGENTS.md` overrides these defaults. Vocabulary: [`../CONTEXT.md`](../CONTEXT.md).

## Pick branch

| Signal| Branch|
|---|---|
| plan mode, phased plan| `plan`|
| implement, fix, feature (default)| `implement`|
| "should we build X?"| stop → `product-owner`|
| multi-repo or long-running orchestration| stop → `brain`|

## Shared prep

1. **Classify:** `surgical` | `design`.
   - Axioms always-on; `architecture` only when `design` is earned.
   - Earn `design` on: dual ownership, shallow modules, boundary primitive obsession, structural cleanup, measured perf, type-driven refactor, named patterns; ambiguous → `design`. Packs may only append "also earn when…" signals.
   - A plan phase or Brain slice brief inherits its classification and decisions.
   - `design` earned without inheritance → invoke `architecture`, record seam decisions in the plan or milestone ledger **before** code.
2. **Route by touched files** (not repo-wide presence).

| Touched| Load|
|---|---|
| `.rb` / gem / plain Ruby| `ruby-dev`|
| Rails-shaped| `ruby-dev` + `ruby-on-rails-dev`|
| `.swift`, SwiftUI / WidgetKit / AppKit| `swift-dev`|
| `.ts` / `.tsx` / `.js` / `.jsx`| `typescript-dev`|
| `.rs`| `rust-dev`|

3. **On signal:** tests, dual paths, acceptance → [`reference/surgical-laws.md`](reference/surgical-laws.md); material API claim: ladder repo docs + in-tree usage → Dash → Context7 → pack docset → say unknown; Dash recipe `search_documentation` → `load_documentation_page`; committing/executing a plan or delegating → [`reference/plan.md`](reference/plan.md). `AGENTS.md` load, security, observability cues: [`../CONTEXT.md`](../CONTEXT.md).
4. **Compat:** internal vs stable public. Possibly-breaking stable-surface change without clear permission → ask first.
5. **Validation:** `make check` (fast loop) and `make ready` (CI parity, before push); missing → repo-native entrypoints plus a Discovery to add both. Narrow → broad. Claim green only on an observed exit 0 per cited command. Check the diff against every `AGENTS.md` rule naming a touched surface; loading a rule does not apply it.
   - **Fix before check:** run the repo fixer (Makefile `lintfix`/`fix`/`format` → manifest script → tool autofix) before each check and after each failure, output to `/dev/null`; keep touched-file hunks only; unsafe only per `AGENTS.md`; skip generated trees. Then check, one line per offense (`--format emacs`); hand-edit only leftovers.
6. **Ordered identifiers** other branches also mint (migration versions, numbered files, sequence ids) come from the framework generator or the clock, never hand-picked; re-check duplicates after merging the base.
7. **Worktree** only when the checkout is dirty, another writer may be active, or work runs in parallel; remove it after the PR opens. Skip as a Hand or inside a worktree.
8. **Scope:** out-of-scope finds go to Ledger `Discoveries`.
9. **CI cost:** Linux; sub-minute checks join a job; macOS only path-filtered or on release; timeout ≈2× a run. `AGENTS.md` CI policy wins; `release-only`/`none` counts as set.

## Branch reference

- **`plan`** — no code; contract in [`reference/plan.md`](reference/plan.md).
- **`implement`** — Shared prep → routed `{lang}-dev` → execute → post-delivery Assure → Handoff.

## Handoff

Emit the **Delivery Ledger** ([`../CONTEXT.md`](../CONTEXT.md)) at delivery.

- **Post-delivery Assure** (before the report): run on any risk cue (`design`, large diff, stable-surface change, security, migration, concurrency, perf, tests) or a review ask — prefer a subagent: `review.gil` `findings` on the Ledger → Findings + Readiness; else in-session. `surgical` with green gates and no cue skips it (state why); Hands skip it. `quality` only on explicit merge-prep, boy-scout, authorized P0/P1.
- Landing: global `CLAUDE.md` Delivery owns it.
- Post-Assure Yes/Conditional: non-obvious maintenance → repo `AGENTS.md`.

## Completion criteria

Shared prep decided; exit-0 honesty; commits made/deferred; Assure done or skip stated; PR opened or pushed, `claude-tidy` lists nothing of this task, or why not; nothing untracked left; lockfile changed → dependencies re-synced.
