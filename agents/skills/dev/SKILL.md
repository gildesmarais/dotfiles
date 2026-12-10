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
| review, findings, merge prep| stop → `review.gil`|
| open / slice / comment a PR| stop → `pull-request`|
| Jira key/URL or GitHub issue URL/`#N`| stop → `ticket`|

## Shared prep

1. **Classify:** `surgical` | `design`.
   - Axioms always-on; `architecture` only when `design` is earned.
   - Earn `design` on: dual ownership, shallow modules, boundary primitive obsession, structural cleanup, measured perf, type-driven refactor, named patterns; ambiguous → `design`. Packs may only append "also earn when…" signals.
   - A prompt naming a plan path and phase id inherits its classification and decisions.
   - `design` earned without inheritance → invoke `architecture`, record seam decisions in the plan or milestone ledger **before** code.
2. **Route by touched files** (not repo-wide presence); ask only when signals are absent or contradictory.

| Touched| Load|
|---|---|
| `.rb` / gem / plain Ruby| `ruby-dev`|
| Rails-shaped| `ruby-dev` + `ruby-on-rails-dev`|
| `.rs`| `rust-dev`|
| `.swift` (non-UI)| `swift-dev`|
| SwiftUI / WidgetKit / AppKit UI| `swift-dev` + `swiftui-dev`|
| `.ts` / `.tsx` / `.js` / `.jsx`| `typescript-dev`|

3. **On signal:** tests, dual paths, acceptance → [`reference/surgical-laws.md`](reference/surgical-laws.md); material API claim → [`reference/api-truth.md`](reference/api-truth.md); committing/executing a plan or delegating → [`reference/plan.md`](reference/plan.md). `AGENTS.md` load, security, observability cues: [`../CONTEXT.md`](../CONTEXT.md).
4. **Compat:** internal vs stable public. Possibly-breaking stable-surface change without clear permission → ask first.
5. **No destructive git** unless explicitly asked.
6. **Validation:** repo-native entrypoints, narrow → broad. Claim green only on an observed exit 0 per cited command. Check the diff against every `AGENTS.md` rule naming a touched surface; loading a rule does not apply it.
   - **Fix before check:** run the repo fixer (Makefile `lintfix`/`fix`/`format` → manifest script → `rubocop -a`, `eslint --fix`, `cargo clippy --fix`, `swiftlint --fix`) before each check and after each failure, output to `/dev/null`; keep touched-file hunks only; unsafe only per `AGENTS.md`; skip generated trees. Then check, one line per offense (`--format emacs`); hand-edit only leftovers.
7. **Ordered identifiers** other branches also mint (migration versions, numbered files, sequence ids) come from the framework generator or the clock, never hand-picked; re-check duplicates after merging the base.
8. **Modernize touched code:** rewrite only symbols/blocks the change touches, never whole or untouched files, to the current idiom of the version the repo declares (`.ruby-version`, Gemfile Rails, tsconfig, Cargo edition, Swift tools version), never newer.
   - Behavior-preserving, own `refactor:` commit before the behavior commit, gate green between. Skip for a one-line hotfix or if it would outgrow review; note in Discoveries.
   - Mechanically checkable idiom → propose a linter rule in Discoveries.
9. **Worktree:** `implement` never edits the main checkout: `git fetch`, `git worktree add .claude/worktrees/<slug> -b <branch> origin/<default>`; `EnterWorktree` it. After the PR opens: `ExitWorktree` keep, `git worktree remove <path>`, `git branch -d <branch>`. Skip as a Hand, inside a worktree, or when committing on default.

## Branch reference

- **`plan`** — no code; contract in [`reference/plan.md`](reference/plan.md).
- **`implement`** — Shared prep → routed `{lang}-dev` → execute → post-delivery Assure → Handoff.

## Handoff

Path: `$dev` ⇄ `architecture` → `review.gil` → `pull-request`; never reverse. Emit the **Delivery Ledger** ([`../CONTEXT.md`](../CONTEXT.md)) at delivery.

- **Post-delivery Assure** (before the report): run for `design`, a stable-surface change, a security/perf/tests cue, or a land ask — prefer a subagent: `review.gil` `findings` on the Ledger → Findings + Readiness; else in-session. `surgical` with green gates and no cue skips it (state why); Hands skip it. `quality` only on explicit merge-prep, boy-scout, authorized P0/P1.
- **Land by default:** green gate + Assure Yes/Conditional or stated skip → `pull-request` `open`. Skip on opt-out or as a Hand.
- Repeated pain or non-obvious fix → `harvest`.
- Post-Assure Yes/Conditional: non-obvious maintenance → repo `AGENTS.md`.

## Completion criteria

- **`plan`**: every todo names files, one discovered gate, a Conventional Commit message; no code.
- **`implement`**: Shared prep decided; exit-0 honesty; commits made/deferred; Assure done or skip stated; PR opened, worktree removed, or why not.
