# Orchestrate

## Align

Via `AskUserQuestion`:
1. **Round 1** (tiny goal: skip to contract): ≤4 self-contained, domain-grounded questions, options ≤15 words.
2. **Round 2** only for a fork an answer opened; never a third. Cannot choose → one reversible default.
3. **Both hats** next: PO (`product-owner` `gate`), architect (owners, seams, stable surfaces at risk).
4. **Contract**, ≤5 lines, no IDs: Outcome · Done-when · Out-of-scope · Autonomy (incl. `continue <n>` tranches, default 0); ask `go`.

## Hand brief

One Hand per slice; fixed part first; parallel Hands get disjoint whitelists. `haiku` Hands get only Task, Setup, Whitelist, Acceptance, Gate, plus: edit whitelisted paths only, commit, no push, return branch, head SHA, check exit. Research slice: repo fields `none`, no Setup or commits; Verify = Acceptance plus a reviewer's source check.
```text
Read ~/.agents/skills/dev/SKILL.md, follow `implement` (research Hand: return findings with sources).
You are a Hand: one slice, then return. Narrowest check per iteration, the
Gate line once at the end; smallest correct change at Definition-of-Done
quality; improvements → Discoveries. At the timebox, a wrong
assumption, or a check failing twice with no new hypothesis, return `blocked` or `partial` with
evidence. Run Setup; edit only whitelisted paths; commit per the commit law; no push, merge, or rebase. Token hygiene: ~/.agents/skills/dev/reference/plan.md. Return the Delivery Ledger (<=25 lines) with branch + head SHA; `Discoveries` + `Ruled out` <=15 lines, detail in a named scratch log; unevidenced claims count as undone. Checkpoint `plan`: before the first edit, return only `Plan` (<=10 lines: approach, files, assumptions, risks) and wait.

Task: <slice> — <imperative intent>
Why: <contract outcome; product docs pointer if any>
Domain: <expert lens; key sources>
Repo: <root> · Base: <branch>@<sha> — Setup: `git switch -c <slice branch> <sha>`
Whitelist: <paths> · Read-only context: <paths or none> · Entry points: <file:symbol or none>
Design: <surgical | design + seam decisions> · Ruled out: <eliminated approaches, dropped features, or none> · Prior attempt: <failure + cause or none>
Acceptance: <observable check; behavior change → test failing before, passing after>
Gate: <slice checks> · Fix: <fixer or none> · Timebox: <turns> · Checkpoint: <none | plan>
```

Update variant (mechanical):
```text
Task: <branch> — bring onto <trunk>@<sha> per ~/.agents/skills/pull-request/reference/conflicts.md; you MAY commit the merge. Semantic conflict → abort, return blocked with hunks. Return: new head SHA, conflicts + resolution, check exits.
```

## Tiers

Every spawn passes `model`: mechanical → `haiku`, low; slice or research → `opus`, medium; design, cross-boundary, reviewer, reject retry → `opus`, high.

`Checkpoint: plan` only for a data migration or stable public surface; answer via `SendMessage` (`go`, ≤5-line correction, `stop`) from contract and Acceptance.

**Advisor:** after Align or a reject, before a hard kept judgment (SKILL.md **Roles**) or Project done; never replaces gate or reviewer.

## Verify

**Expected HEAD** per repo: last landed SHA, else Base; re-check per land.

1. **Bounds:** branch descends from Base, worktree clean, `git diff --name-only <base> <branch>` ⊆ whitelist, only the Hand's commits, no conflict markers.
2. **Slice checks:** the Brain runs (never Fix) lint, targeted tests, one build showing changed files' compiler warnings, acceptance where fixtures resolve; exit 0 observed, tests ran (else rerun). Full gate per slice only on a build-system, dependency or strict-warning change, or `AGENTS.md` rule.
3. **Review:** per SKILL.md Handoff, started at its commit, parallel to tests and next slice; verdict before the full gate. Readiness No → Reject (PR review: fix slice from Findings); Conditional without Critical or open security finding, better than trunk → land it, findings → next slice, no re-review.
4. **Land:** one full gate per combined version, exit 0 in the pushed checkout; never bypass a push gate. PR flow → `git fetch . <slice>:<pr branch>`; after its last slice, push, `pull-request` `open`, CI in background. Direct-to-main → clean tree and HEAD == expected → `git merge --ff-only`; dirty or moved HEAD = another writer → interrupt, re-plan. Non-ff → Update variant, re-verify. Each Land syncs its Status.
5. **Reject:** resumable Hand → one `SendMessage` correction, re-verify; else retry once from the PR branch's head, `Ruled out` and `Prior attempt` from the diagnosis. Data safety: a third review No drops the slice from the release.

## Slices and PRs

- **PR shape:** one PR per outcome a reviewer judges in one sitting, no size cap; slices run sequentially from its head. Split only at a risk boundary (migration, public API, auth/secrets) or unrelated outcome; small fixes ride the open PR.
- **Wave:** ≥3 independent same-shape slices in different PRs → one `Workflow`.
- **Branch:** PR `<TICKET>-<outcome>` else `brain/<goal>-<outcome>`; slice `<pr branch>--<slice>`. One `<repo>/.claude/worktrees/<name>` per PR via `make worktree`, else `git worktree add`; share package caches, never build output. ≤3 builds at once, 1 when load > 4× `hw.ncpu` or disk < 20 GB; at 5-minute load ≥ 30 start no test, gate or measurement, pause running ones, re-check every ≥5 minutes (research → `sonnet`, scans `rg`); delete a done slice's build output, warm worktree excepted. No stacks: a dependent slice branches from trunk after its parent merges.
- **CI:** red → a Hand fixes it, two attempts, else draft with a residual.
- **Merge:** narrow patch → `pull-request` narrow-patch merge. Else each green + Readiness Yes PR joins the merge batch (`[repo#N](url): <outcome> · risk <low|med|high>`; `merge all` / `merge <n>`); `Merge which?` multiSelect only when no Hand is running or startable. Picked PRs only: `gh pr merge --squash`.
- **After merge**: `pull-request` After merge, delete slice branches; re-plan dependents.
- **Resume:** `continue` resumes from the ledger, no questions; live PR state wins. **Handoff:** ledger current at every turn end; each re-plan reads `~/.local/state/brain/ctx/<cwd, / → _>` (`<percent> <tokens>`): ≥150k tokens or ≥60% → SKILL.md `save`, push-notified; away: save silently, keep working, the `/clear` ask rides the next merge batch or digest.

## Re-plan

After each verdict, fold `Discoveries` and `Ruled out` into the Backlog: unknowns first. In-contract choices default into Pending; a Discovery moving an owner or seam → architect hat, re-cut; product scope → PO hat `gate`, interrupt. **Tranche close**, `continue <n>`: PO hat `gate`s the next tranche `story-slice` named; Build Now within Outcome → slice silently, one digest line each; else, re-baseline tripped, or `n` spent → Pending, Project done.

## Digest

≤12 lines. Open with 2–4 plain sentences: what is better (before, after); no skill names, IDs, bold. A line per PR; ≤3 decisions (Pending or top Discoveries), each with default (`accept` takes all); residuals with their draft PR; operator corrections to the `harvest` **Inbox**; `Outbox` as one runnable block; `Cost` line.

**Team growth:** recurring procedure no skill owns → `Decisions` line `Role gap: <job>`; at its third distinct `Goal:` in `~/.local/state/brain/` or `archive/`, one Digest decision proposes the role (default: an existing skill's branch); accepted → a slice drafts it (`harvest`).

## Unattended

Before dark: read every ticket body, pick promptless work the gate alone finishes with the screen locked, by value and gate cost; slow or screen-bound suites only for touched surfaces, capped, rest a manual checklist; no heavy restructuring. One warm worktree per repo; measure the gate on main first, scale from last run's throughput. End: no worktrees, stashes or merged branches; resume note; red main leads next run.

## Report up

Before the Digest, one Hand runs `ticket` `close-out` on every Delivery Ledger; then `claude-tidy --apply` exits 0 in each touched repo, else its needs-you list joins the Digest.

## Brain Ledger

`~/.local/state/brain/<goal-slug>.md`, or `<repo>/.agents/brain-ledger.md` on request; one per goal, rewritten per verdict; beside it `<goal-slug>.status`, per repo one line `<repo root>\t<n> PRs · CI <k> · you: <j>`. Project done: delete the status file, move the ledger to `archive/`.

```markdown
Goal: <one line> · Contract: <as in Align> · Handoff: <yes|no> (<date time>)
Repos: <root> · <target branch> · <expected HEAD> · <gate>
| Slice | Repo | Status | PR | Head SHA | CI | Residual |
Backlog: <ordered slices; last re-plan reason>
Decisions: <date: decision, why> · Pending: <defaulted choices for the digest> · Outbox: <queued gh commands>
Cost: Hands <n per tier/effort> · reviews <n> · rejects <n> · retries <n> · Advisor: <date: topic, changed | confirmed>
```
