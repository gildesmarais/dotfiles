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
| Commit, push, create PR              | [**open**](reference/open.md)           |
| Split a branch into PRs              | [**slice**](reference/slice.md)         |
| Update PR title/body                 | [**retitle**](reference/retitle.md)     |
| Post verified findings               | [**comment**](reference/comment.md)     |
| Fix review feedback                  | [**resolve**](reference/resolve.md)     |
| Reply on threads only                | [**reply**](reference/reply.md)         |
| Fix failing CI / Actions run         | [**fix-ci**](reference/fix-ci.md)       |
| Resolve conflicts / rebase onto base | [**conflicts**](reference/conflicts.md) |
| Assess a Dependabot PR               | [**dependabot**](reference/dependabot.md) |
| Changelog / release notes            | [**release-notes**](reference/release-notes.md) |

**Unblock chain** ("unblock", "make merge-ready", "get this PR green"): refresh PR state each pass; **conflicts** → **resolve** → **fix-ci**; stop on `needs-user`.

Routing edges: "address/fix PR comments" → **resolve**, not reply. Verified-findings ledger → **comment**; "review the PR" / "post review" without one → `review.gil`.

## Shared prep

- Tools: `git`, `gh`, `jq`, non-interactive. Target PR: given, else current branch; ask if ambiguous.
- Threads for **resolve**/**reply**: `./scripts/gh-review-comments --filter unresolved --format json <pr-url>` .
- **CI wait**: `./scripts/pr-ci-wait [--ready] <pr>` via `run_in_background`, once per push.
- **gh writes**: check PR state (draft, closed, `mergeStateStatus`) first; run merges and long writes in the background after **CI wait** green, merges pinned `--match-head-commit <sha>`. Over ~60s, a prompt, or a denial: park the exact command in the `Outbox`, retry once, continue other work.
- Frugal fetches: failing-job logs only; unresolved threads only; explicit `--json` fields.
- **Push gate**: push only finished commits with an observed green `make ready` (else the repo's full gate). No WIP or probe pushes. Every push runs paid CI: batch fixes into one push; merge base only for conflicts or a required up-to-date check.
- Comment policy and global outward-text rules: [`reference/gh-api.md`](reference/gh-api.md). Never auto-approve. **Narrow-patch merge** (standing approval): one concern (fix, chore, docs, patch bump), no stable-surface break, migration, auth/secrets, new dependency, release/publish, and Readiness Yes from a fresh-context agent review on the current head (docs-only and patch bumps skip review) → after **CI wait** green, `gh pr merge --squash` (or the repo's only allowed method). Else ask.
- **After merge** (any merger; direct-to-main: after the push): `claude-tidy --apply`; resolve or report its needs-you list.

## Branch reference

Load only the matched branch's reference. **open** and **retitle** also load [`reference/pr-narrative.md`](reference/pr-narrative.md); **comment**, **resolve**, **reply** load [`reference/gh-api.md`](reference/gh-api.md) when posting.

## Handoff

- Multi-repo attention → `ops-github`; never ask "want a PR?".
- After landing, non-obvious review fixes, or systemic CI → `harvest` (`distill`; `debt` → `.agents/debt-ledger.md`).

## Completion criteria

Per-branch **Done when** in the reference. Unblock: conflicts clear, threads triaged, CI green or blockers named.
