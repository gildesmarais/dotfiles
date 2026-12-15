# Orchestrate

Optimize wall-clock to shippable at full Definition of Done.

## Align

Via `AskUserQuestion`, before any Hand:

1. **Round 1** (tiny goal: skip to contract): ≤4 self-contained, domain-grounded questions, default first, marked Recommended.
2. **Round 2** only when an answer opened a real fork. Never a third.
3. **Contract**, ≤5 lines, no IDs: Outcome · Done-when · Out-of-scope · Autonomy. One question: `go` or amend. `go` starts work.

## Hand brief

One Hand per slice. Fixed part first, task fields last (cached); parallel Hands get disjoint whitelists.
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
you MAY commit the merge. Unpushed branch: rebase. Keep both sides; generated swagger → main's
copy, regenerate. Semantic conflict → abort, return blocked with hunks.
Return: new head SHA, conflicts + resolution, check exits.
```

## Tiers

Per spawn `model` + `effort` (default `opus`):

- mechanical (rename, lint, format, config) → `haiku`, low; read-only sweep → `sonnet`, medium.
- slice or research needing judgment → `opus`, medium; design or cross-boundary → high.
- reviewer, or the retry after a reject → `opus`, high.
- `Checkpoint: plan` only for a data migration or stable public surface; answer via `SendMessage` (`go`, ≤5-line correction, or `stop`) against contract and Acceptance, never by reading source.

**Advisor:** unset with 3+ slices or multiple repos → suggest once. Call after Align, a reject, and before Project done; it never replaces a gate or reviewer.

## Verify

Once per slice. **Expected HEAD** per repo: last landed SHA, else Base; re-check (`git rev-parse`) before each land.

1. **Bounds:** branch descends from Base, worktree clean, `git diff --name-only <base> <branch>` ⊆ whitelist; `git log <base>..<branch>` holds only the Hand's commits, no conflict markers.
2. **Gate:** the Brain runs gate (never Fix) + acceptance; exit 0 observed.
3. **Review:** reviewer Hand; Readiness No → Reject.
4. **Land:** PR flow → push, `pull-request` `open`, CI in the background. Direct-to-main → tree clean and HEAD == expected → `git merge --ff-only`; else never patch: dirty tree or moved HEAD = another writer → interrupt, re-plan overlapping slices; non-ff → Update variant, re-verify.
5. **Reject:** resumable Hand → one `SendMessage` correction, re-verify. Else discard the worktree and retry once a tier higher, `Ruled out` and `Prior attempt` filled from the diagnosis.

## Slices and PRs

- **Wave:** ≥3 independent same-shape slices → one `Workflow` of parallel Hands, then Verify each.
- **Branch:** `<TICKET>-<slice>`, else `brain/<goal>-<slice>`, in its own `<repo>/.claude/worktrees/<name>` checkout via the repo's `make worktree` target, else an absolute path (`git -C <repo> worktree add` resolves a relative path against `<repo>`) (share package caches, never build output; remove when CI is clean). No stacks (squash merge strands children): a dependent slice waits for its parent to merge, then branches from the new trunk; `gh stack` only where the repo enabled stacked PRs.
- **CI:** red → a Hand fixes it, two attempts, else draft with a residual. Narrow patch → merge per `pull-request`; never wait for merge otherwise.
- **Resume:** re-poll `gh pr checks`; live state beats the ledger.

## Re-plan

After each verdict, fold `Discoveries` and `Ruled out` into the Backlog (ledger only, one-line reason each). Unknowns first, cosmetic last; cut scope before stretching time (cuts become residuals). Choices inside the contract take the Brain's default into Pending; product scope → `product-owner` `gate` and interrupt.

## Digest

Once, at Project done (push-notify too), ≤12 lines, links per **Operator surface**: one line per shipped PR; ≤3 decisions from Pending or top Discoveries, each with a default (`accept` takes all; accepted ones become slices); residuals, each with its draft PR.

## Brain Ledger

`~/.local/state/brain/<goal-slug>.md`, or `<repo>/.agents/brain-ledger.md` on request. Dated; rewrite per verdict.

```markdown
Goal: <one line> · Contract: <outcome · done-when · out-of-scope · autonomy>
Repos: <root> · <target branch> · <expected HEAD> · <gate>
| Slice | Repo | Status | PR | Head SHA | CI | Residual |
Backlog: <ordered slices; last re-plan reason>
Decisions: <date: decision, why> · Pending: <defaulted choices for the digest>
```
