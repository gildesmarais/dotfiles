---
name: dev
description: >-
  Build entry: classify, route language packs, phase commits. Use for implement,
  fix, feature, code change, implementation or phased plan, optimize, hot
  path, profile.
disable-model-invocation: false
---

# Dev

Single Build entry. Load packs/overlays by name, never paste their bodies. Repo `AGENTS.md` overrides these defaults. Vocabulary: [`../CONTEXT.md`](../CONTEXT.md).

## Pick branch

| Signal                                             | Branch                  |
| -------------------------------------------------- | ----------------------- |
| implementation plan, plan mode, phased plan        | `plan`                  |
| implement, fix, feature, change the code (default) | `implement`             |
| "should we build X?"                               | stop → `product-owner`  |
| multi-repo or long-running orchestration           | stop → `brain`          |
| assure / findings / tests review / merge prep      | stop → `review.gil`     |
| open / slice / comment a PR                        | stop → `pull-request`   |
| Jira key/URL or GitHub issue URL/`#N`              | stop → `ticket`         |

## Shared prep

1. **Classify:** `surgical` | `design` | `review-hand-off` (→ stop → `review.gil`).
   - Axioms always-on ([`architecture/reference/axioms.md`](../architecture/reference/axioms.md)); `architecture` `SKILL.md` + matched references only when `design` is earned.
   - Earn `design` on: dual ownership, shallow modules, primitive obsession across boundaries, structural cleanup, measured perf, type-driven refactor, named patterns. Ambiguous → `design`. Packs may only append "also earn when…" signals.
   - A prompt naming a plan path and phase id inherits that classification and its architecture decisions; no second pass.
   - `design` earned without inheritance → invoke `architecture` and record seam decisions in the plan or milestone ledger **before** writing code.
2. **Route by touched files** (not repo-wide presence); multi-load OK; packs load their own `reference.md` only on its signal; validate per surface; ask only when signals are absent or contradictory.

   | Touched                                                                   | Load                                |
   | ------------------------------------------------------------------------- | ----------------------------------- |
   | `.rb` / gem / plain Ruby                                                  | `ruby-dev`                         |
   | Rails-shaped (controllers, policies, serializers, workers, migrations, …) | `ruby-dev` + `ruby-on-rails-dev`    |
   | `.rs`                                                                     | `rust-dev`                         |
   | `.swift` (non-UI)                                                         | `swift-dev`                         |
   | SwiftUI / WidgetKit / AppKit UI                                           | `swift-dev` + `swiftui-dev`         |
   | `.ts` / `.tsx` / `.js` / `.jsx`                                           | `typescript-dev`                   |

3. **On signal:** tests / dual paths / acceptance → [`reference/surgical-laws.md`](reference/surgical-laws.md); material API claim → [`reference/api-truth.md`](reference/api-truth.md); committing or executing a plan, or delegating to subagents → [`reference/plan.md`](reference/plan.md). **AGENTS.md load**, security and observability cues: [`../CONTEXT.md`](../CONTEXT.md).
4. **Compat:** classify internal vs stable public. Possibly-breaking change to a stable surface with unclear permission → ask first. No silent shims or breaks.
5. **No destructive git** (`push --force`, hard reset, …) unless explicitly asked.
6. **Validation:** repo-native entrypoints, narrow → broad, per phase. Claim green only on an observed exit 0 per cited command. Check the diff against every `AGENTS.md` rule naming a touched surface (file kind, layer, route); loading a rule does not apply it.
   - **Fix before check:** run the repo fixer (Makefile `lintfix`/`fix`/`format` → manifest script → `rubocop -a`, `eslint --fix`, `cargo clippy --fix`, `swiftlint --fix`) before each check and after each failure, output to `/dev/null`; keep touched-file hunks; unsafe only per `AGENTS.md`; never generated trees. Then check, one line per offense (`--format emacs`); hand-edit only leftovers.
7. **Ordered identifiers** other branches also mint (migration versions, numbered files, sequence ids) come from the framework generator or the clock, never hand-picked; re-check for duplicates after merging the base.
8. **Modernize touched code:** rewrite only symbols/blocks the change touches, never whole files or untouched files, to the current idiom of the version the repo declares (`.ruby-version`, Gemfile Rails, tsconfig target/strict, Cargo edition, Swift tools version), never newer.
   - Behavior-preserving, in its own `refactor:` commit before the behavior commit, gate green between. Skip for a one-line hotfix or when it would outgrow review; note it in Discoveries.
   - A mechanically checkable idiom → propose a linter rule in Discoveries, not more prose.
   - Hands: this is part of the smallest correct change.

## Branch reference

- **`plan`** — writes no code; contract and checklists in [`reference/plan.md`](reference/plan.md).
- **`implement`** — Shared prep → routed `{lang}-dev` → execute → post-delivery Assure → Handoff.

## Handoff

Path: `$dev` ⇄ `architecture` → `review.gil` → `pull-request`; never reverse. Emit the **Delivery Ledger** ([`../CONTEXT.md`](../CONTEXT.md)) at delivery → `review.gil`.

- **Post-delivery Assure** (before the delivery report): run it for `design`, a stable-surface change, a matched security/perf/tests cue, or a land ask — prefer a subagent running `review.gil` `findings` with the Ledger, returning only Findings + Readiness; else reload in-session. A `surgical` change with green gates and no cue skips it (state why). `quality` only on explicit merge-prep / boy-scout / authorized P0/P1.
- **Land by default:** green gate + Assure Yes/Conditional or stated skip → `pull-request` `open`. Skip on opt-out or as a Hand.
- `harvest` when pain repeats, a fix was non-obvious, or asked.
- Forward doc (post-Assure, Yes/Conditional): non-obvious maintenance → repo `AGENTS.md`; skip if self-documenting.

## Completion criteria

- **`plan`**: every todo names files, one discovered gate, a Conventional Commit message; no code written.
- **`implement`**: classification + axioms (+ architecture decisions if design); compat decided; exit-0 honesty; commits made/deferred; Assure done or trivial skip stated; PR opened or why not.
