# Plan

`$dev` `plan` contract and phase-commit law.

## Plan contract

The planning session writes no code. Each todo names:

- exact repo-relative files
- one gate from repo evidence (`AGENTS.md`, `Makefile`, CI), fixer first; none trustworthy → halt, name the missing contract
- its Conventional Commit message

Embed these checklist lines where signaled:

- **finish:** one home per fact; golden-path invariants (cite `AGENTS.md`); non-goals + residual risks with mitigations.
- **tests** (behavior changes): each phase names its test flight height per `surgical-laws.md`.
- **rollout** (schema/backfill, skewed clients, live auth/state): per **Rollout Skew**; Cutover is a later todo.

## Commit law

- Off default: after each plan phase or surgical milestone, validate → ≥1 [Conventional Commit](https://www.conventionalcommits.org/) (v1.0.0) with a rationale body before the next.
- On default: commit only when asked (once at plan time, or up front for a surgical change); otherwise defer and record the deferral in the Delivery Ledger. Never silently on main/master.

## Execution

Per todo: change only its files, run fixer then gate (exit 0 observed), commit its message with only those files staged; a gate failing twice on one phase stops the run. After the last commit, one `review.gil` `findings` in chat; code-needing findings → follow-up plan. Resume by comparing todos to `git log`.

## Token hygiene

- Closed brief: exact files, one command, stop condition; cite `AGENTS.md`, never restate it. Disjoint file sets when parallel; read-only surveys only when more than one grep.
- Mechanical → cheapest tier; torn on design, unknowns, or cross-boundary → higher: a rejected attempt costs the orchestrator more than the tier saves.
