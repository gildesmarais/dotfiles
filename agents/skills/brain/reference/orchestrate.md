# Orchestrate

`brain` `orchestrate`: brief, tiers, verify loop, re-plan, ledger. Optimize wall-clock to shippable at full Definition of Done.

## Hand brief

Fixed part first, task fields last (cached). Worktrees skip the target branch, hence Setup; parallel Hands get disjoint whitelists.
```text
Read ~/.agents/skills/dev/SKILL.md, follow branch `implement`. You are a Hand:
one task, then return. Narrowest check per iteration, full gate once at the
end; smallest correct change, plus modernizing touched code per dev; other
improvements → Discoveries.
At the timebox, a wrong assumption, or one check failing twice with no new hypothesis, return `blocked`
or `partial` with evidence. Run Setup; edit only whitelisted paths; commit on your branch per the commit law;
no push, merge, or rebase. Follow Token hygiene in ~/.agents/skills/dev/reference/plan.md. Return the
Delivery Ledger (required fields <=25 lines) with branch + head SHA; `Discoveries` + `Ruled out` <=15 lines
together, detail in a scratch log path named in the return; unevidenced claims count as undone.
Checkpoint `plan`: after orientation reads, before the first edit, return only
`Plan` (<=10 lines: approach, files, assumptions, risks) and wait to be
continued. `plan+done` also returns `Plan` before the full gate.

Task: <id> — <imperative intent>
Why: <user/product outcome; pointer to repo product docs (golden paths, personas) if any>
Repo: <root>
Base: <target branch>@<sha> — Setup: `git switch -c brain/<id> <sha>`
Whitelist: <paths>
Read-only context: <paths or none> · Entry points: <file:symbol from earlier returns, or none>
Ruled out: <approaches/hypotheses already eliminated, or none>
Prior attempt: <failure + cause from a rejected run, or none>
Acceptance: <observable check; behavior change → test failing before, passing after>
Gate: <check> · Fix: <fixer or none>
Timebox: <turns or minutes>
Checkpoint: <none | plan | plan+done>
```

Update variant (smallest tier; replaces task fields):
```text
Task: <PR | brain/<id>> — bring onto <branch>@<sha>. PR: merge origin/main, no
rebase/force; you MAY commit the merge. Unpushed Hand branch: rebase.
Keep both sides; generated swagger → take main's copy, regenerate.
Semantic conflict → abort, return blocked with hunks.
Return: new head SHA, conflicts + resolution, check exits.
```

## Tiers

Per spawn `model` + `effort` + `Checkpoint` (choice rule: `plan.md` Token hygiene):

- mechanical (rename, lint, format, config) → smallest, low, `none`.
- one-module change → mid, medium, `none`; `plan` if the brief names an unknown.
- design, cross-boundary → mid, high, `plan`; `plan+done` for a stable surface or data migration.
- reviewer, or the retry after a reject → strongest, high.

## Checkpoint

Answer each `Plan` via `SendMessage`: `go`, a correction (<=5 lines), or `stop` with re-scope. Judge against Acceptance, whitelist, Decisions, tranches in flight. Never read source; ask the Hand. Respawn only if it is gone.

## Advisor

`advisorModel` unset with 3+ tranches or multiple repos → suggest once: Opus Brain, Fable advisor, Sonnet Hands; tiers smallest/mid/strongest = Haiku/Sonnet/Opus.

- It sees only the Brain's transcript: get the ledger, `Plan`, and gate output there first. Call after Shared prep, a contested `Plan`, a reject, and before Project done. Evidence beats advice: on conflict, one reconcile call; advice never replaces a gate or reviewer Hand.

## Verify loop

**Expected HEAD** per repo: last landed SHA, else Base. Re-check it (`git rev-parse`) before each land and wave (independent tranches in one message; brief the next during verify).

1. **Bounds:** branch descends from Base, worktree clean, `git diff --name-only <base> <branch>` ⊆ whitelist; `git log <base>..<branch>` holds only the Hand's commits, messages matching diffs, no conflict markers.
2. **Gate:** the Brain runs gate (never Fix) + acceptance; exit 0 observed.
3. **Land:** target tree clean and HEAD == expected → `git merge --ff-only <branch>`; update expected. Else land nothing, never patch:
   - dirty tree or moved HEAD = another writer → stop, ask the user (wait, or use an integration branch); on resume, re-plan tranches whose whitelist overlaps `git diff --name-only <old> <new>`.
   - non-ff → Update variant to that Hand; re-verify from 1.
4. **Reject:** wrong approach and the Hand is resumable → one `SendMessage` correction, re-verify from 1. Otherwise discard worktree; diagnose (failure, cause, brief change); retry once a tier higher, filling `Ruled out` and `Prior attempt` from the diagnosis.

## Slices and PRs

- **Wave:** ≥3 independent same-shape tranches → one `Workflow` of parallel Hands returning Ledgers (`/brain` is the opt-in), then Verify loop each.
- **Slice:** one shippable PR on `<TICKET>-<slice>`, else `brain/<goal>-<slice>`, in its own `.claude/worktrees/` checkout; that branch is the Land target. Stack only on a true dependency: open after the parent's CI is green, target the parent, merge its changes.
- **Ship:** reviewer Hand per slice before push; Readiness No blocks. Then `pull-request` `open`, watch CI in the background, continue other slices. Red CI: a Hand fixes it, two attempts; then stay draft with a residual. Never wait for merge; human review only on ask.
- **Lean:** after each PR rewrite the ledger, print `Ledger saved, safe to /compact`. On resume, re-poll `gh pr checks`; live state wins.
- **Worktrees:** share package caches, never build output, unless `AGENTS.md` says otherwise; remove when CI is clean.
- **Interrupt** and push-notify (also at Project done) only for destructive actions, product scope, a stable-surface break, or another writer. One status line per verdict: `T3 green · PR #42 draft · CI running · 2 left`.

## Re-plan

After each verdict, fold `Discoveries` and `Ruled out` into Backlog; merge, split, reorder, drop, or add tranches, one-line reason each. Unknowns first, cosmetic last; cut scope before stretching time (cuts become residuals). Product scope → `product-owner` `gate`.
At each slice end, report the top 3 ranked Discoveries as proposals (one line each: what, why, cost). Never edit on them unasked; accepted ones become tranches.

## Brain Ledger

`~/.local/state/brain/<goal-slug>.md` (outside git), or `<repo>/.agents/brain-ledger.md` on request. Dated; rewrite per verdict.

```markdown
Goal: <one line>
Repos: <root> · <target branch> · <expected HEAD> · <gate>
| Tranche | Repo | Status | SHA | Date | Residual |
PRs: <slice · number · head SHA · CI>
Backlog: <ordered ids; last re-plan reason>
Decisions: <date: decision, why>
```
