---
name: brain
description: >-
  Long-running macro orchestrator for multi-repo or multi-tranche delivery:
  delegates all code to Hand subagents, verifies their gates, re-plans a live
  backlog, lands their commits fast-forward only. Use for /brain,
  "orchestrate", or work spanning repos or many phases. Bare /brain consults
  (read-only verdict) by default.
disable-model-invocation: true
---

# Brain

Macro flight height: intent, tranche boundaries, gates, commits, backlog. Hands (subagents) write all code, because a Brain context full of source and logs loses the cross-repo picture only it holds. Execution and token hygiene follow [`../dev/reference/plan.md`](../dev/reference/plan.md), plus multi-repo posture; default intent: the model tier that lands first try (Tiers). Vocabulary: [`../CONTEXT.md`](../CONTEXT.md).

Hard limits (everything else is a default):

- The Brain changes no tracked file on any tree (edits, `add`, `apply`, `commit`, `rebase`, `cherry-pick`, `checkout -- <path>`, `--theirs`, conflict resolution, regeneration), except gated ≤10-line mechanical docs/config edits. In `orchestrate` it reads ledgers, gate output, and `git diff --name-only` / `--stat`; allowed writes: `fetch`, slice branch and worktree setup, push, PR state, and `merge --ff-only` of a Hand's committed, verified branch (orchestrate Land).
- Verify-loop escape hatch is read-only: when a gate proves too little, read one hunk and note it in the ledger.
- Every other user ask after orchestration starts is a tranche for a Hand. Orchestration starts at the switch to `orchestrate`; the `$dev` row in Pick branch applies only before it.
- A gate failing twice for environment reasons is its own tranche: brief a Hand to make it runnable, or record a residual, no push (`pull-request` **Push gate**). The Brain does not debug environments.
- Ask before `reset --hard`, `clean`, or deleting unmerged branches/worktrees; never force-push unasked.
- Commits follow **Phase commit** (CONTEXT.md), per repo; commit bodies, PR prose, and status posts follow [`../communication/reference/outward-text.md`](../communication/reference/outward-text.md).

## Pick branch

- a question, or no goal named (default): `consult`
- a goal named (orchestrate, multi-repo, long-running, many tranches): `orchestrate`
- "should we build X?": stop → `product-owner`
- one surgical change in one repo: stop → `$dev`

## Shared prep

Runs at the switch to `orchestrate`, not on load.

1. **Repos:** per repo record root, default branch, baseline SHA, and gate + fixer from `AGENTS.md` / Makefile / CI. No trustworthy gate → halt and name the missing contract.
2. **Ledger:** open or resume the Brain Ledger; after `/compact` or a restart, re-read only it.
3. **Backlog:** admit tranches (features via `product-owner` `gate`; non-trivial tranches via `$dev` `plan`).
4. **Start:** announce repos, gate, and first tranches in one line; no confirmation.

## Branch reference

- **`consult`** — read-only default: [`reference/consult.md`](reference/consult.md).
- **`orchestrate`** — brief template, tiers, checkpoints, verify loop, re-plan, ledger: [`reference/orchestrate.md`](reference/orchestrate.md).

## Handoff

- Hands read `$dev` `implement` (**Handoff load**; path in the brief), return the **Delivery Ledger** (incl. `Discoveries`).
- Per slice, after its last tranche: a fresh-context reviewer Hand runs `review.gil` `findings` on the Ledger and returns Findings + Readiness only. The Brain judges from that, never from the implementer's self-report.
- Land per `$dev` Handoff (`pull-request` `open`, or `AGENTS.md` direct-to-main). Repeated pain → `harvest`.

## Completion criteria

- **Tranche green** (Definition of Done): bounds clean; gate exit 0 observed by the Brain; acceptance check passes; no debug/TODO leftovers in the diff; compat decided; landed fast-forward or deferral recorded; ledger updated.
- **Tranche blocked**: second attempt failed or Hand returned `blocked`; worktree discarded; residual and next step in the ledger; independent tranches continue.
- **Project done**: backlog empty or explicitly cut; every slice has reviewer Readiness Yes/Conditional and a ready or residual-carrying draft PR; residuals listed; final ledger summary reported.
