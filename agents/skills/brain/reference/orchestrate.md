# Orchestrate

Optimize wall-clock to shippable at full Definition of Done.

## Align

Via `AskUserQuestion`, before any Hand:

1. **Round 1** (tiny goal: skip to contract): ≤4 self-contained, domain-grounded questions, default first marked Recommended; options ≤15 words.
2. **Round 2** only for a fork an answer opened; never a third.
3. **Both hats** before the contract: PO (`product-owner` `gate`: value, out-of-scope), architect (axioms: owners, seams, stable surfaces at risk); a tree survey is a research Hand (`architecture` `structure-survey`).
4. **Contract**, ≤5 lines, no IDs: Outcome · Done-when · Out-of-scope · Autonomy. One question: `go` or amend. `go` starts work.

## Hand brief

One Hand per slice; fixed part first, task fields last (cached); parallel Hands get disjoint whitelists. `haiku` Hands skip the fixed part and skill loading: Task, Setup, Whitelist, Acceptance, Gate, plus edit whitelisted paths only, commit, no push, return branch, head SHA, check exit. Research slice: repo fields `none`, no Setup or commits; Verify = Acceptance plus a reviewer check of sources.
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

Every Hand runs `opus`; effort is the cost lever: mechanical (rename, lint, format, config) → `haiku`, low; slice or research → medium; design, cross-boundary, reviewer, reject retry → high.

`Checkpoint: plan` only for a data migration or stable public surface; answer via `SendMessage` (`go`, ≤5-line correction, `stop`) from contract and Acceptance, never source.

**Advisor** (on): call after Align, a reject, before a hard kept judgment (SKILL.md **Roles**), and before Project done; never replaces a gate or reviewer.

## Verify

Once per slice. **Expected HEAD** per repo: last landed SHA, else Base; re-check before each land.

1. **Bounds:** branch descends from Base, worktree clean, `git diff --name-only <base> <branch>` ⊆ whitelist, `git log <base>..<branch>` only the Hand's commits, no conflict markers.
2. **Gate:** the Brain runs gate (never Fix) + acceptance; exit 0 observed.
3. **Review:** risk-cue slice → reviewer Hand now; else once on the PR diff after its last slice, before push. Readiness No → Reject (PR review: a fix slice from the Findings).
4. **Land:** PR flow → fast-forward the PR branch to the slice (`git fetch . <slice>:<pr branch>`); after its last slice, push, `pull-request` `open`, CI wait in background. Direct-to-main → clean tree and HEAD == expected → `git merge --ff-only`; dirty tree or moved HEAD = another writer → interrupt, re-plan overlapping slices, never patch; non-ff → Update variant, re-verify.
5. **Reject:** resumable Hand → one `SendMessage` correction, re-verify; else retry once at high effort from the PR branch's head, `Ruled out` and `Prior attempt` filled from the diagnosis.

## Slices and PRs

- **PR shape:** one PR per outcome a reviewer judges in one sitting, no size cap; its slices run sequentially, each branched from the PR branch's head in its worktree. Split only at a risk boundary (migration, public API, auth/secrets) or unrelated outcome; a small fix to an open PR's outcome rides on it.
- **Wave:** ≥3 independent same-shape slices in different PRs → one `Workflow` of parallel Hands, then Verify each.
- **Branch:** PR `<TICKET>-<outcome>`, else `brain/<goal>-<outcome>`; slice `<pr branch>--<slice>`. One `<repo>/.claude/worktrees/<name>` per PR (main checkout assumed busy) via `make worktree`, else `git worktree add <absolute path>`; share package caches, never build output. No stacks: a dependent slice waits for its parent's merge, then branches from the new trunk; `gh stack` only where the repo enabled stacked PRs.
- **CI:** red → a Hand fixes it, two attempts, else draft with a residual.
- **Merge:** narrow patch → `pull-request` narrow-patch merge. Else each green + Readiness Yes PR joins the merge batch, one linked line (`[repo#N](url): <outcome> · risk <low|med|high>`) plus push notification (`merge all` / `merge <n>`); the `Merge which?` multiSelect only when no Hand is running or startable. Only explicitly picked PRs merge (`gh pr merge --squash`).
- **After merge** (also operator merges, seen at each re-plan): `pull-request` After merge, plus delete slice branches; re-plan dependents.
- **Resume:** `continue` resumes from the ledger, no questions; live PR state beats the ledger.
- **Handoff:** at each re-plan read `~/.local/state/brain/ctx/<cwd, / → _>` (context %, from the status line); ≥60 → rewrite the same ledger with `Handoff: yes`, push-notify, ask the operator to run `/clear`, then `/brain`.

## Re-plan

After each verdict, fold `Discoveries` and `Ruled out` into the Backlog (ledger only, one-line reason each): unknowns first, cosmetic last; cut scope before stretching time (cuts become residuals). In-contract choices take the Brain's default into Pending; a Discovery moving an owner or seam → architect hat, re-cut dependents; product scope → PO hat `gate` and interrupt.

## Digest

Once, at Project done, ≤12 lines. It opens with 2–4 plain sentences on what is better for the operator now, said as to a colleague: before and after, no skill names, IDs, or bold. Then a line per shipped PR; ≤3 decisions (Pending or top Discoveries), each with a default (`accept` takes all; accepted ones become slices); residuals with their draft PR; operator corrections from `Decisions` appended to the harvest inbox (distill offered at 3+); `Cost` line and advisor changed/confirmed tally.

**Team growth:** a slice needing a recurring procedure no skill owns → ledger `Decisions` line `Role gap: <job>`. At Project done, a job on a third distinct `Goal:` across `~/.local/state/brain/` and `archive/` → one Digest decision proposing the role, default a branch of an existing skill, a new skill only if it can't be one; accepted → a slice drafts it (`harvest` `distill`). Never added unasked.

## Report up

At Project done, before the Digest, unasked: one Hand runs `ticket` `close-out` on every slice's Delivery Ledger; then `claude-tidy --apply` in each touched repo exits 0 (owners: `pull-request` After merge, `$dev`), else its needs-you list goes in the Digest. The Digest links the close-out and follow-ups.

## Brain Ledger

`~/.local/state/brain/<goal-slug>.md`, or `<repo>/.agents/brain-ledger.md` on request; one per goal. Dated; rewrite per verdict, with `<goal-slug>.status` beside it for the status line: per repo one line `<repo root>\t<n> PRs · CI <k> · you: <j>`. At Project done delete the status file and move the ledger to `archive/`.

```markdown
Goal: <one line> · Contract: <outcome · done-when · out-of-scope · autonomy>
Repos: <root> · <target branch> · <expected HEAD> · <gate>
| Slice | Repo | Status | PR | Head SHA | CI | Residual |
Backlog: <ordered slices; last re-plan reason>
Decisions: <date: decision, why> · Pending: <defaulted choices for the digest>
Cost: Hands <n per tier/effort> · reviews <n> · rejects <n> · retries <n> · Advisor: <date: topic, changed | confirmed>
```
