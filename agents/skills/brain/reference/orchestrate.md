# Orchestrate

Optimize wall-clock to shippable at full Definition of Done.

## Align

Via `AskUserQuestion`, before any Hand:

1. **Round 1** (tiny goal: skip to contract): ≤4 self-contained, domain-grounded questions, default first, marked Recommended.
2. **Round 2** only for a real fork an answer opened; never a third.
3. **Contract**, ≤5 lines, no IDs: Outcome · Done-when · Out-of-scope · Autonomy. One question: `go` or amend. `go` starts work.

## Hand brief

One Hand per slice. `haiku` Hands get only the task fields with the exact change, files, and check; no skill loading. Fixed part first, task fields last (cached); parallel Hands get disjoint whitelists.
```text
Read ~/.agents/skills/dev/SKILL.md, follow `implement` (research Hand: return findings with sources).
You are a Hand: one slice, then return. Plan your own steps; narrowest check per iteration, full
gate once at the end; smallest correct change; improvements → Discoveries. At the timebox, a wrong
assumption, or a check failing twice with no new hypothesis, return `blocked` or `partial` with
evidence. Run Setup; edit only whitelisted paths; commit per the commit law; no push, merge, or
rebase. Token hygiene: ~/.agents/skills/dev/reference/plan.md. Return the Delivery Ledger (<=25
lines) with branch + head SHA; `Discoveries` + `Ruled out` <=15 lines, detail in a named scratch log;
unevidenced claims count as undone. Checkpoint `plan`: before the first edit, return only `Plan`
(<=10 lines: approach, files, assumptions, risks) and wait.

Task: <slice> — <imperative intent>
Why: <contract outcome; product docs pointer if any>
Domain: <expert lens; key sources>
Repo: <root> · Base: <branch>@<sha> — Setup: `git switch -c <slice branch> <sha>`
Whitelist: <paths> · Read-only context: <paths or none> · Entry points: <file:symbol or none>
Ruled out: <eliminated approaches or none> · Prior attempt: <failure + cause or none>
Acceptance: <observable check; behavior change → test failing before, passing after>
Gate: <check> · Fix: <fixer or none> · Timebox: <turns> · Checkpoint: <none | plan>
```

Research slice: repo fields `none`, no Setup or commits; Verify is Acceptance plus a reviewer check of sources.

Update variant (mechanical tier; replaces task fields):
```text
Task: <PR | slice branch> — bring onto <branch>@<sha>. PR: merge origin/main, no rebase/force;
you MAY commit the merge. Unpushed branch: rebase. Keep both sides; generated files → main's
copy, regenerate. Semantic conflict → abort, return blocked with hunks.
Return: new head SHA, conflicts + resolution, check exits.
```

## Tiers

Every Hand runs `opus`; effort is the cost lever. Mechanical (rename, lint, format, config) → `haiku`, low. Slice or research → medium; design, cross-boundary, reviewer, or the retry after a reject → high.

`Checkpoint: plan` only for a data migration or stable public surface; answer via `SendMessage` (`go`, ≤5-line correction, or `stop`) against contract and Acceptance, never by reading source.

**Advisor** (on): call after Align, a reject, and before Project done; it never replaces a gate or reviewer.

## Verify

Once per slice. **Expected HEAD** per repo: last landed SHA, else Base; re-check (`git rev-parse`) before each land.

1. **Bounds:** branch descends from Base, worktree clean, `git diff --name-only <base> <branch>` ⊆ whitelist; `git log <base>..<branch>` holds only the Hand's commits, no conflict markers.
2. **Gate:** the Brain runs gate (never Fix) + acceptance; exit 0 observed.
3. **Review:** reviewer Hand; Readiness No → Reject.
4. **Land:** PR flow → push once the PR's last slice verifies, `pull-request` `open`, CI wait in the background. Direct-to-main → tree clean and HEAD == expected → `git merge --ff-only`; else never patch: dirty tree or moved HEAD = another writer → interrupt, re-plan overlapping slices; non-ff → Update variant, re-verify.
5. **Reject:** resumable Hand → one `SendMessage` correction, re-verify. Else discard the worktree and retry once at high effort, `Ruled out` and `Prior attempt` filled from the diagnosis.

## Slices and PRs

- **PR shape:** one PR per outcome a reviewer judges in one sitting, no size cap; its slices run sequentially on its branch, each Hand's Base the previous head. Split only at a risk boundary (migration, public API, auth/secrets) or an unrelated outcome. A small fix to an open PR's outcome rides on that PR.
- **Wave:** ≥3 independent same-shape slices → one `Workflow` of parallel Hands, then Verify each.
- **Branch:** `<TICKET>-<slice>`, else `brain/<goal>-<slice>`, in its own `<repo>/.claude/worktrees/<name>` checkout (assume the main checkout busy) via the repo's `make worktree` target, else `git worktree add <absolute path>`; share package caches, never build output. No stacks (squash merge strands children): a dependent slice waits for its parent to merge, then branches from the new trunk; `gh stack` only where the repo enabled stacked PRs.
- **CI:** red → a Hand fixes it, two attempts, else draft with a residual.
- **Merge:** narrow patch → `pull-request` narrow-patch merge. Else green + Readiness Yes PRs collect into one batch question, `Merge which?` (multiSelect, linked, all Recommended); picked → `gh pr merge --squash`. Never wait on the batch.
- **After merge** (also merges the operator made, seen at each re-plan): remove worktree, delete local and remote branch, fetch trunk, re-plan dependents.
- **Resume:** `continue` resumes from the ledger without questions; re-poll `gh pr checks`; live state beats the ledger.

## Re-plan

After each verdict, fold `Discoveries` and `Ruled out` into the Backlog (ledger only, one-line reason each). Unknowns first, cosmetic last; cut scope before stretching time (cuts become residuals). Choices inside the contract take the Brain's default into Pending; product scope → `product-owner` `gate` and interrupt.

## Digest

Once, at Project done, ≤12 lines: one line per shipped PR; ≤3 decisions from Pending or top Discoveries, each with a default (`accept` takes all; accepted ones become slices); residuals, each with its draft PR.

## Brain Ledger

`~/.local/state/brain/<goal-slug>.md`, or `<repo>/.agents/brain-ledger.md` on request. Dated; rewrite per verdict, with `~/.local/state/brain/<goal-slug>.status` beside it: one line `<repo root>\t<n> PRs · CI <k> · you: <j>` for the status line.

```markdown
Goal: <one line> · Contract: <outcome · done-when · out-of-scope · autonomy>
Repos: <root> · <target branch> · <expected HEAD> · <gate>
| Slice | Repo | Status | PR | Head SHA | CI | Residual |
Backlog: <ordered slices; last re-plan reason>
Decisions: <date: decision, why> · Pending: <defaulted choices for the digest>
```
