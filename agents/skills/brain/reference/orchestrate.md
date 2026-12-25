# Orchestrate

## Align

Via `AskUserQuestion`:
1. **Round 1** (tiny goal: skip to contract): ≤4 self-contained, domain-grounded questions, default first marked Recommended, options ≤15 words.
2. **Round 2** only for a fork an answer opened; never a third. An operator who cannot choose gets one reversible default (union, keep-all, freeze), not the same fork again.
3. **Both hats** before the contract: PO (`product-owner` `gate`), architect (owners, seams, stable surfaces at risk).
4. **Contract**, ≤5 lines, no IDs: Outcome · Done-when · Out-of-scope · Autonomy (incl. `continue <n>` tranches, default 0); ask `go`.

## Hand brief

One Hand per slice; fixed part first, task fields last; parallel Hands get disjoint whitelists. `haiku` Hands get only Task, Setup, Whitelist, Acceptance, Gate, plus: edit whitelisted paths only, commit, no push, return branch, head SHA, check exit. Research slice: repo fields `none`, no Setup or commits; Verify = Acceptance plus a reviewer's source check.
```text
Read ~/.agents/skills/dev/SKILL.md, follow `implement` (research Hand: return findings with sources).
You are a Hand: one slice, then return. Narrowest check per iteration, full
gate once at the end; smallest correct change, with full judgment and rigor at Definition-of-Done
quality, never correctness traded for speed; improvements → Discoveries. At the timebox, a wrong
assumption, or a check failing twice with no new hypothesis, return `blocked` or `partial` with
evidence. Run Setup; edit only whitelisted paths; commit per the commit law; no push, merge, or rebase. Token hygiene: ~/.agents/skills/dev/reference/plan.md. Return the Delivery Ledger (<=25 lines) with branch + head SHA; `Discoveries` + `Ruled out` <=15 lines, detail in a named scratch log; unevidenced claims count as undone. Checkpoint `plan`: before the first edit, return only `Plan` (<=10 lines: approach, files, assumptions, risks) and wait.

Task: <slice> — <imperative intent>
Why: <contract outcome; product docs pointer if any>
Domain: <expert lens; key sources>
Repo: <root> · Base: <branch>@<sha> — Setup: `git switch -c <slice branch> <sha>`
Whitelist: <paths> · Read-only context: <paths or none> · Entry points: <file:symbol or none>
Design: <surgical | design + seam decisions> · Ruled out: <eliminated approaches, dropped features, or none> · Prior attempt: <failure + cause or none>
Acceptance: <observable check; behavior change → test failing before, passing after>
Gate: <check> · Fix: <fixer or none> · Timebox: <turns> · Checkpoint: <none | plan>
```

Update variant (mechanical tier):
```text
Task: <branch> — bring onto <trunk>@<sha> per ~/.agents/skills/pull-request/reference/conflicts.md; you MAY commit the merge. Semantic conflict → abort, return blocked with hunks. Return: new head SHA, conflicts + resolution, check exits.
```

## Tiers

Every spawn passes `model`: mechanical (rename, lint, format, config) → `haiku`, low; slice or research → `opus`, medium; design, cross-boundary, reviewer, reject retry → `opus`, high.

`Checkpoint: plan` only for a data migration or stable public surface; answer via `SendMessage` (`go`, ≤5-line correction, `stop`) from contract and Acceptance, never source.

**Advisor:** after Align, after a reject, before a hard kept judgment (SKILL.md **Roles**), before Project done; never replaces gate or reviewer.

## Verify

Once per slice. **Expected HEAD** per repo: last landed SHA, else Base; re-check each land.

1. **Bounds:** branch descends from Base, worktree clean, `git diff --name-only <base> <branch>` ⊆ whitelist, only the Hand's commits, no conflict markers.
2. **Gate:** the Brain runs gate (never Fix) + acceptance where fixtures resolve; exit 0 observed with tests run (none ran: rerun).
3. **Review:** per SKILL.md Handoff, before push at the latest. Readiness No → Reject (PR review: fix slice from Findings).
4. **Land:** PR flow → `git fetch . <slice>:<pr branch>`; after its last slice, push, `pull-request` `open` (away: `Outbox`), CI in background. Direct-to-main → clean tree and HEAD == expected → `git merge --ff-only`; dirty tree or moved HEAD = another writer → interrupt, re-plan, never patch. Non-ff → Update variant, re-verify. Each Land syncs its Status (away: `Outbox`).
5. **Reject:** resumable Hand → one `SendMessage` correction, re-verify; else retry once at high effort from the PR branch's head, `Ruled out` and `Prior attempt` from the diagnosis.

## Slices and PRs

- **PR shape:** one PR per outcome a reviewer judges in one sitting, no size cap; slices run sequentially from its head. Split only at a risk boundary (migration, public API, auth/secrets) or unrelated outcome; a small fix to an open PR rides on it.
- **Wave:** ≥3 independent same-shape slices in different PRs → one `Workflow`, Verify each.
- **Branch:** PR `<TICKET>-<outcome>` else `brain/<goal>-<outcome>`; slice `<pr branch>--<slice>`. One `<repo>/.claude/worktrees/<name>` per PR via `make worktree`, else `git worktree add`; share package caches, never build output. No stacks: a dependent slice branches from trunk after its parent merges.
- **CI:** red → a Hand fixes it, two attempts, else draft with a residual.
- **Merge:** narrow patch → `pull-request` narrow-patch merge (away: `Outbox`). Else each green + Readiness Yes PR joins the merge batch (`[repo#N](url): <outcome> · risk <low|med|high>`, push-notified; `merge all` / `merge <n>`); `Merge which?` multiSelect only when no Hand is running or startable. Only picked PRs merge (`gh pr merge --squash`).
- **After merge**: `pull-request` After merge, delete slice branches; re-plan dependents.
- **Resume:** `continue` resumes from the ledger, no questions; live PR state wins. **Handoff:** ledger current at every turn end; each re-plan reads `~/.local/state/brain/ctx/<cwd, / → _>` (`<percent> <tokens>`): ≥150k tokens or ≥60% → SKILL.md `save`, push-notified; away: save silently, keep working, the `/clear` ask rides the next merge batch or digest.

## Re-plan

After each verdict, fold `Discoveries` and `Ruled out` into the Backlog: unknowns first; cut scope before stretching time. In-contract choices default into Pending; a Discovery moving an owner or seam → architect hat, re-cut; product scope → PO hat `gate`, interrupt. **Tranche close**, `continue <n>`: PO hat `gate`s the next tranche `story-slice` named; Build Now within Outcome → slice silently, one digest line each; else, re-baseline tripped, or `n` spent → Pending, Project done.

## Digest

At Project done, ≤12 lines. Open with 2–4 plain sentences on what is better (before, after), no skill names, IDs, or bold. A line per PR; ≤3 decisions (Pending or top Discoveries), each with a default (`accept` takes all; accepted ones become slices); residuals with their draft PR; operator corrections appended to the harvest inbox (distill offered at 3+); `Outbox` as one runnable block; `Cost` line and advisor changed/confirmed tally.

**Team growth:** a slice needing a recurring procedure no skill owns → `Decisions` line `Role gap: <job>`. A job on a third distinct `Goal:` in `~/.local/state/brain/` or `archive/` → one Digest decision proposing the role (default a branch of an existing skill); accepted → a slice drafts it (`harvest` `distill`). Never unasked.

## Unattended

Away: gh writes follow SKILL.md **Hard limits**. Before dark: read every ticket body, pick promptless work. Size by value and gate cost: what the gate alone finishes with the screen locked; slow or screen-bound suites only for touched surfaces, capped, rest a manual checklist; no heavy restructuring. One warm worktree per repo; measure the gate on main first, scale from last run's throughput. Between tranches keep disk above a floor. Denied push: one retry, then digest it. End: no worktrees, stashes or merged branches left; resume note; red main leads next run.

## Report up

Before the Digest, one Hand runs `ticket` `close-out` on every slice's Delivery Ledger (away: writes wait in `Outbox`); then `claude-tidy --apply` exits 0 in each touched repo, else its needs-you list joins the Digest.

## Brain Ledger

`~/.local/state/brain/<goal-slug>.md`, or `<repo>/.agents/brain-ledger.md` on request; one per goal, rewritten per verdict, with `<goal-slug>.status` beside it: per repo one line `<repo root>\t<n> PRs · CI <k> · you: <j>`. At Project done delete the status file; move the ledger to `archive/`.

```markdown
Goal: <one line> · Contract: <as in Align> · Handoff: <yes|no> (<date time>)
Repos: <root> · <target branch> · <expected HEAD> · <gate>
| Slice | Repo | Status | PR | Head SHA | CI | Residual |
Backlog: <ordered slices; last re-plan reason>
Decisions: <date: decision, why> · Pending: <defaulted choices for the digest> · Outbox: <queued gh commands>
Cost: Hands <n per tier/effort> · reviews <n> · rejects <n> · retries <n> · Advisor: <date: topic, changed | confirmed>
```
