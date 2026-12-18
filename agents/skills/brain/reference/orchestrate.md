# Orchestrate

Optimize wall-clock to shippable at full Definition of Done.

## Align

Via `AskUserQuestion`, before any Hand:

1. **Round 1** (tiny goal: skip to contract): ≤4 self-contained, domain-grounded questions, default first, marked Recommended; options ≤15 words each.
2. **Round 2** only for a real fork an answer opened; never a third.
3. **Both hats** before the contract: PO (`product-owner` `gate`: value, out-of-scope) and architect (axioms: owner modules, seams, stable surfaces at risk); a tree survey is a research Hand (`architecture` `structure-survey`).
4. **Contract**, ≤5 lines, no IDs: Outcome · Done-when · Out-of-scope · Autonomy. One question: `go` or amend. `go` starts work.

## Hand brief

One Hand per slice. `haiku` Hands skip the fixed part and skill loading; their brief is Task, Setup, Whitelist, Acceptance, Gate, plus: edit only whitelisted paths, commit, no push; return branch, head SHA, check exit. Fixed part first, task fields last (cached); parallel Hands get disjoint whitelists. Research slice: repo fields `none`, no Setup or commits; Verify is Acceptance plus a reviewer check of sources.
```text
Read ~/.agents/skills/dev/SKILL.md, follow `implement` (research Hand: return findings with sources).
You are a Hand: one slice, then return. Narrowest check per iteration, full
gate once at the end; smallest correct change, with full judgment and rigor at Definition-of-Done
quality, never correctness traded for speed; improvements → Discoveries. At the timebox, a wrong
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
Design: <surgical | design + seam decisions> · Ruled out: <eliminated approaches or none> · Prior attempt: <failure + cause or none>
Acceptance: <observable check; behavior change → test failing before, passing after>
Gate: <check> · Fix: <fixer or none> · Timebox: <turns> · Checkpoint: <none | plan>
```

Update variant (mechanical tier; replaces task fields):
```text
Task: <branch> — bring onto <trunk>@<sha> per ~/.agents/skills/pull-request/reference/conflicts.md;
you MAY commit the merge. Semantic conflict → abort, return blocked with hunks.
Return: new head SHA, conflicts + resolution, check exits.
```

## Tiers

Every Hand runs `opus`; effort is the cost lever. Mechanical (rename, lint, format, config) → `haiku`, low. Slice or research → medium; design, cross-boundary, reviewer, or the retry after a reject → high.

`Checkpoint: plan` only for a data migration or stable public surface; answer via `SendMessage` (`go`, ≤5-line correction, or `stop`) against contract and Acceptance, never by reading source.

**Advisor** (on): call after Align, a reject, before a hard kept judgment (SKILL.md **Roles**), and before Project done; it never replaces a gate or reviewer.

## Verify

Once per slice. **Expected HEAD** per repo: last landed SHA, else Base; re-check before each land.

1. **Bounds:** branch descends from Base, worktree clean, `git diff --name-only <base> <branch>` ⊆ whitelist; `git log <base>..<branch>` holds only the Hand's commits, no conflict markers.
2. **Gate:** the Brain runs gate (never Fix) + acceptance; exit 0 observed.
3. **Review:** risk-cue slice → reviewer Hand now; else once on the PR diff after its last slice, before push. Readiness No → Reject (PR review: a fix slice from the Findings).
4. **Land:** PR flow → fast-forward the PR branch to the slice (`git fetch . <slice>:<pr branch>`); after its last slice, push, `pull-request` `open`, CI wait in the background. Direct-to-main → tree clean and HEAD == expected → `git merge --ff-only`; else never patch: dirty tree or moved HEAD = another writer → interrupt, re-plan overlapping slices; non-ff → Update variant, re-verify.
5. **Reject:** resumable Hand → one `SendMessage` correction, re-verify. Else retry once at high effort from the PR branch's head, `Ruled out` and `Prior attempt` filled from the diagnosis.

## Slices and PRs

- **PR shape:** one PR per outcome a reviewer judges in one sitting, no size cap; its slices run sequentially, each branched from the PR branch's head in the PR's worktree. Split only at a risk boundary (migration, public API, auth/secrets) or an unrelated outcome. A small fix to an open PR's outcome rides on that PR.
- **Wave:** ≥3 independent same-shape slices in different PRs → one `Workflow` of parallel Hands, then Verify each.
- **Branch:** PR branch `<TICKET>-<outcome>`, else `brain/<goal>-<outcome>`; slice branch `<pr branch>--<slice>`. One `<repo>/.claude/worktrees/<name>` checkout per PR (assume the main checkout busy) via the repo's `make worktree` target, else `git worktree add <absolute path>`; share package caches, never build output. No stacks: a dependent slice waits for its parent to merge, then branches from the new trunk; `gh stack` only where the repo enabled stacked PRs.
- **CI:** red → a Hand fixes it, two attempts, else draft with a residual.
- **Merge line:** `[repo#N](url): <outcome> · risk <low|med|high>`.
- **Merge:** narrow patch → `pull-request` narrow-patch merge. Else each green + Readiness Yes PR joins the merge batch: one linked chat line plus push notification (`merge all` / `merge <n>`); the `Merge which?` multiSelect only when no Hand is running or startable. Only picked PRs merge (`gh pr merge --squash`).
- **After merge** (also merges the operator made, seen at each re-plan): `pull-request` After merge, plus delete slice branches; re-plan dependents.
- **Resume:** `continue` resumes from the ledger without questions; live PR state beats the ledger.
- **Handoff:** at each re-plan read `~/.local/state/brain/ctx/<cwd, / → _>` (context %, written by the status line); ≥60 → rewrite the same ledger with `Handoff: yes` (never a new file per chunk), push-notify, and ask the operator to run `/clear`, then `/brain`.

## Re-plan

After each verdict, fold `Discoveries` and `Ruled out` into the Backlog (ledger only, one-line reason each). Unknowns first, cosmetic last; cut scope before stretching time (cuts become residuals). Choices inside the contract take the Brain's default into Pending; a Discovery that moves an owner or seam → architect hat, re-cut dependents; product scope → PO hat `gate` and interrupt.

## Digest

Once, at Project done, ≤12 lines: one line per shipped PR; ≤3 decisions from Pending or top Discoveries, each with a default (`accept` takes all; accepted ones become slices); residuals, each with its draft PR; operator corrections from `Decisions` appended to the harvest inbox (distill offered at 3+); the ledger's `Cost` line and advisor changed/confirmed tally. **Team growth:** a slice needing a recurring procedure no skill owns → ledger `Decisions` line `Role gap: <job>`. At Project done, count distinct `Goal:` lines with that job across `~/.local/state/brain/` and its `archive/`; third goal → one Digest decision proposing the role, default a branch of an existing skill (README proliferation guard), a new skill only when it can't be one. Accepted → a slice drafts it (`harvest` `distill`); never added unasked.

## Report up

At Project done, before the Digest, unasked: brief one Hand to run `ticket` `close-out` with every slice's Delivery Ledger. Then confirm each touched repo has a clean `git status` and only its main checkout in `git worktree list` (owners: `pull-request` After merge, `$dev`); delete the status file. The Digest links the close-out and the follow-ups.

## Brain Ledger

`~/.local/state/brain/<goal-slug>.md`, or `<repo>/.agents/brain-ledger.md` on request. Dated; rewrite per verdict, with `~/.local/state/brain/<goal-slug>.status` beside it for the status line: per repo one line `<repo root>\t<n> PRs · CI <k> · you: <j>`; delete it at Project done, then move the ledger to `archive/`. One ledger per goal.

```markdown
Goal: <one line> · Contract: <outcome · done-when · out-of-scope · autonomy>
Repos: <root> · <target branch> · <expected HEAD> · <gate>
| Slice | Repo | Status | PR | Head SHA | CI | Residual |
Backlog: <ordered slices; last re-plan reason>
Decisions: <date: decision, why> · Pending: <defaulted choices for the digest>
Cost: Hands <n per tier/effort> · reviews <n> · rejects <n> · retries <n> · Advisor: <date: topic, changed | confirmed>
```
