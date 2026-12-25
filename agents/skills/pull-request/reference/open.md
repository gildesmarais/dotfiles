# Open

Finished local change → commit → push → `gh pr create`. Autonomous; ask only when a required input is underivable.

## Ticket

First match of `/[A-Z][A-Z0-9]+-\d+/` in `git branch --show-current`; an explicit `#N` or issue URL from the session is a GitHub ticket whatever `.agents/tracker.md` says (absent → infer); a leading `<N>-` branch prefix needs tracker kind github. Found → key in commit title, PR title, and body, in the GitHub reference form of [`../../ticket/reference/github.md`](../../ticket/reference/github.md) (Ticket ID, Post-PR sync). None → ticketless; request one only in a top-level interactive session if repo law requires it.

## Commit scope

- Session-touched files only, as explicit `git add` paths after `git status --short`. Evidence order: session → stated task → minimal dirty set. Ambiguous → ask.
- Never clean, revert, or stash unrelated changes; staged diff must equal the intended files.
- Cite Assure evidence if available; never block an explicit open.
- Repo you don't own: first prove the bug with a failing public-API test, audit the whole component, grep every consumer of anything removed, get a fresh-context review, turn the fork's CI green; one complete proposal, never piecemeal.

## Commit message

Prefer Build's phase commits; if dirty, one commit of session-touched files, Conventional Commits ([`../../dev/reference/plan.md`](../../dev/reference/plan.md)), ticket right after scope:

```text
type(scope): [ABC-123] summary
type(scope): summary
```

`Resolves: DEBT-<NUMBER>`: [`../../harvest/reference/debt.md`](../../harvest/reference/debt.md).

## PR

- Title/body per [`pr-narrative.md`](pr-narrative.md), from full `base...HEAD`; list only validation run.
- Base: the repo's default branch, unless the repo declares another.
- Open needs the **Push gate** (SKILL.md); red → stop, report. On default branch → branch first, unless `AGENTS.md` says direct-to-main: then commit and push to default, no PR.
- Release-fed default branch (repo says so) → each push or merge is release-grade: user-facing change complete or unreachable.
- Push with upstream, then `gh pr create --draft --base <default> --title … --body …`. `gh` unavailable → manual step.
- **CI wait** `--ready` (SKILL.md): green or no CI → ready; red → stays draft, report. Never merge.

## Ticket sync

PR resolves a ticket → `ticket` **Post-PR sync** without re-asking. Unavailable → report. Own PR owing Delivery Ledger `Rollout` removal → `ticket` `create` Cutover follow-up (same epic); else Residuals. Report ticket ID in Output.

## Output

**Done when** PR URL, CI result, and ticket sync or skip are known. Report: branch, ticket, commit, validation run, PR URL, CI result, ticket status, files left out.

