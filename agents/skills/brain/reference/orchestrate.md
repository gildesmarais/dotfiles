# Orchestrate

`brain` `orchestrate`: brief, tiers, verify loop, re-plan, ledger. Optimize wall-clock to shippable at full Definition of Done.

## Hand brief

Fixed part first, task fields last (cached prefix). Worktrees do not start on the target branch, hence Setup; parallel Hands get disjoint whitelists.

```text
Read ~/.agents/skills/dev/SKILL.md, follow branch `implement`. You are a Hand:
one task, then return. Narrowest check per iteration, full gate once at the
end; smallest correct change, plus modernizing touched code per dev; other
improvements → Discoveries.
At the timebox, a wrong assumption, or one check failing twice with no new hypothesis, return `blocked`
or `partial` with evidence. Run Setup; edit only whitelisted paths; commit on your branch per the commit law;
no push, merge, or rebase. Follow Token hygiene in ~/.agents/skills/dev/reference/plan.md. Return the
Delivery Ledger (<=25 lines) with branch + head SHA; unevidenced claims count as undone.
Checkpoint `plan`: after orientation reads, before the first edit, return only
`Plan` (<=10 lines: approach, files, assumptions, risks) and wait to be
continued. `plan+done` also returns `Plan` before the full gate.

Task: <id> — <imperative intent>
Why: <user/product outcome; pointer to repo product docs (golden paths, personas) when they exist>
Repo: <root>
Base: <target branch>@<sha> — Setup: `git switch -c brain/<id> <sha>`
Whitelist: <paths>
Read-only context: <paths or none> · Entry points: <file:symbol from earlier Plans/Ledgers, or none>
Acceptance: <observable check; behavior change → test failing before, passing after>
Gate: <repo-native command>
Timebox: <turns or minutes>
Checkpoint: <none | plan | plan+done>
```

Update variant (smallest tier; replaces task fields):

```text
Task: <PR | brain/<id>> — bring onto <branch>@<sha>. PR: merge origin/main, no
rebase/force; you MAY commit the merge. Unpushed Hand branch: rebase onto <sha>.
Resolve keeping both sides; generated swagger → take main's copy, regenerate.
Semantic conflict → abort, return blocked with hunks.
Return: new head SHA, conflicted files + resolution, narrow check exit codes.
```

## Tiers

`model` + `effort` + `Checkpoint` per spawn:

- mechanical (rename, lint, format, config) → smallest, low, `none`.
- one-module change → mid, medium, `none`; `plan` when the brief names an unknown.
- design, cross-boundary → mid, high, `plan`; `plan+done` on a stable surface or data migration.
- reviewer, or the retry after a reject → strongest, high.

Choice rule: `plan.md` Token hygiene.

## Checkpoint

The Brain is the advisor: a cheaper Hand keeps its context, the Brain supplies judgment at the two points where it pays. Answer each `Plan` as it lands via `SendMessage` to that Hand: `go`, a correction (<=5 lines), or `stop` with a re-scope. Judge against Acceptance, whitelist, ledger Decisions, and tranches in flight, the picture the Hand lacks. Never read source to answer; ask the Hand. Respawn only when the Hand is gone.

## Advisor

Opt-in: cheaper Brain plus a stronger advisor (Fable class, never weaker than the Brain) via `/advisor <model>`, `--advisor`, or `advisorModel`. Beta tool `advisor_20260301`: no arguments or tools. Off with 3+ tranches or multiple repos → suggest once: Opus Brain, Fable advisor, Sonnet Hands.

- It sees the Brain's transcript, never a Hand's: get the ledger, `Plan`, and gate output there first.
- Call after Shared prep, on a contested `Plan`, after a reject, and before Project done; not per routine tranche.
- Evidence beats advice: on conflict, one reconcile call naming both sides. Advice never replaces a gate or reviewer Hand.

## Verify loop

**Expected HEAD** per repo: last landed SHA, else Base. Re-check it (`git rev-parse`) before each land and wave (independent tranches in one message; brief the next while one verifies).

1. **Bounds:** branch descends from Base, worktree clean, `git diff --name-only <base> <branch>` ⊆ whitelist; `git log <base>..<branch>` holds only the Hand's commits, each message matching its diff, no conflict markers.
2. **Gate:** the Brain runs gate + acceptance on that branch; exit 0 observed.
3. **Land:** target tree clean and HEAD == expected → `git merge --ff-only <branch>`; update expected. Else land nothing; never patch, stage, commit, or resolve conflicts:
   - dirty tree or moved HEAD = another writer → stop, ask the user (wait, or target an integration branch). On resume, re-plan tranches whose whitelist overlaps `git diff --name-only <old> <new>`.
   - non-ff → Update variant to that Hand; re-verify from 1.
4. **Reject:** wrong approach and the Hand is resumable → one correction via `SendMessage`, re-verify from 1. Otherwise discard worktree; diagnose (failure, cause, brief change); retry once revised or a tier higher.

## Slices and PRs

- **Slice:** one shippable PR on `<TICKET>-<slice>`, else `brain/<goal>-<slice>`, in its own `.claude/worktrees/` checkout. That branch is the Land target. Stack only on a true dependency: open after the parent's CI is green, target the parent branch, take its changes by merge.
- **Ship:** reviewer Hand per slice before push; Readiness No blocks. Then `pull-request` `open`, watch CI in the background, and continue independent slices.
- **Red CI:** a Hand fixes it, two attempts at most; then stay draft with a residual. Slice done there or at ready: never wait for merge; handle human review only on ask.
- **Lean:** after each PR rewrite the ledger, print `Ledger saved, safe to /compact`, keep working. On resume, re-poll `gh pr checks`; live state beats the ledger.
- **Worktrees:** share package caches (gems, pnpm store), never build output, unless repo `AGENTS.md` says otherwise. Remove once the PR's CI is clean.
- **Interrupt** only for destructive actions, product scope, a stable-surface break, or another writer. Push-notify only then and at Project done. One status line per verdict: `T3 green · PR #42 draft · CI running · 2 left`.

## Re-plan

After every verdict, fold `Discoveries` into Backlog; merge, split, reorder, drop, or add tranches, one-line reason each. Unknowns first, cosmetic last; cut scope before stretching time (cuts become residuals). Product scope → `product-owner` `gate`.
At each slice end, rank accumulated Discoveries and report the top 3 to the operator as proposals (one line each: what, why, rough cost). Never edit on them unasked; accepted ones become tranches.

## Brain Ledger

`~/.local/state/brain/<goal-slug>.md` (outside git), or `<repo>/.agents/brain-ledger.md` on request. Dated; rewrite after every verdict.

```markdown
Goal: <one line>
Repos: <root> · <target branch> · <expected HEAD> · <gate>
| Tranche | Repo | Status | SHA | Date | Residual |
PRs: <slice · number · head SHA · CI>
Backlog: <ordered ids; last re-plan reason>
Decisions: <date: decision, why>
```
