---
name: pull-request
description: >-
  Pull-request lifecycle: open, slice, retitle, post a verified finding ledger,
  resolve feedback, reply on threads, fix CI, resolve conflicts, unblock a PR.
---

# Pull Request

## Pick branch

| User intent                          | Branch                                  |
| ------------------------------------ | --------------------------------------- |
| Commit, push, open PR                | [**open**](reference/open.md)           |
| Split a branch into PRs              | [**slice**](reference/slice.md)         |
| Update PR title/body                 | [**retitle**](reference/retitle.md)     |
| Post verified findings               | [**comment**](reference/comment.md)     |
| Fix review feedback                  | [**resolve**](reference/resolve.md)     |
| Reply on threads only                | [**reply**](reference/reply.md)         |
| Fix failing CI                       | [**fix-ci**](reference/fix-ci.md)       |
| Conflicts / rebase onto base         | [**conflicts**](reference/conflicts.md) |
| Assess a Dependabot PR               | [**dependabot**](reference/dependabot.md) |
| Release notes                        | [**release-notes**](reference/release-notes.md) |

**Unblock chain** ("unblock", "make merge-ready", "get this PR green"; push per **conflicts**): refresh PR state each pass; **conflicts** → **resolve** → **fix-ci**; stop on `needs-user`.

Routing edges: "fix PR comments" → **resolve**, not reply. Verified-findings ledger → **comment**; "review the PR" / "post review" without one → stop, `review.gil` (`findings` or `publish`).

## Shared prep

- Tools: `git`, `gh`, `jq`, non-interactive. Target PR: given, else current; ask only if none or ambiguous.
- Threads for **resolve**/**reply**: `./scripts/gh-review-comments --filter unresolved --format json <pr-url>`.
- **CI wait**: `./scripts/pr-ci-wait [--ready] <pr>` via `run_in_background`, once per push; output names the result.
- Frugal fetches: failing-job logs, unresolved threads, explicit `--json` fields only.
- **Push gate**: push only finished commits with an observed green `make ready` (else the repo's full gate); CI confirms, never substitutes. No WIP or probe pushes, drafts included. Every push runs paid CI: batch fixes; merge base only for conflicts or a required up-to-date check.
- Comment policy: [`reference/gh-api.md`](reference/gh-api.md). Never auto-approve. **Narrow-patch merge** (standing approval): one concern (fix, chore, docs, patch dependency bump), no stable-surface break, migration, auth/secrets, new dependency, release/publish, and Readiness Yes from a fresh-context review of the head (docs-only and patch bumps skip review) → after **CI wait** green, `gh pr merge --squash` (or the repo's only method). Else ask.
- **Merge and other long gh writes**: check PR state (draft, closed, `mergeStateStatus`), then run in the background, merges pinned `--match-head-commit <sha>`. Over ~60s, a prompt, or a denial: `Outbox` the command, retry once, move on.
- **After merge** (any merger; direct-to-main: after the push): `claude-tidy --apply`; resolve or report its needs-you list; fix new conflicts on open PRs sharing its base before calling any ready.
- Titles, bodies, comments follow outward-text rules.

## Branch reference

Load only the matched branch's reference (unblock: each step). **open**, **retitle** also load [`reference/pr-narrative.md`](reference/pr-narrative.md); posting branches load [`reference/gh-api.md`](reference/gh-api.md).

## Handoff

- Don't ask "want a PR?".
- Multi-repo attention → `ops-github`.
- After landing, non-obvious fixes, or systemic CI → `harvest` (`distill`; `debt` → `.agents/debt-ledger.md`).

## Completion criteria

Per-branch **Done when** in the reference. Unblock: conflicts clear, threads triaged, CI green or blockers reported.
