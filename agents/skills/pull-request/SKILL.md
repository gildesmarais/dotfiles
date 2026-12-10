---
name: pull-request
description: >-
  Pull-request lifecycle: open, slice, retitle, post a verified finding ledger,
  resolve feedback, reply on threads, fix CI, resolve conflicts, unblock a PR.
---

# Pull Request

## Pick branch

| User intent                                                  | Branch                                         |
| ------------------------------------------------------------ | ---------------------------------------------- |
| Commit, push, create PR                         | [**open**](reference/open.md)                  |
| Split a branch into smaller PRs                            | [**slice**](reference/slice.md)                |
| Update PR title/description (no code)                 | [**retitle**](reference/retitle.md)            |
| Post verified findings                     | [**comment**](reference/comment.md)            |
| Fix review feedback (assess, code, push, resolve) | [**resolve**](reference/resolve.md)            |
| Respond on existing threads only; no findings, no code  | [**reply**](reference/reply.md)                |
| Fix failing CI / Actions run                         | [**fix-ci**](reference/fix-ci.md)              |
| Resolve conflicts / rebase onto base                | [**conflicts**](reference/conflicts.md)        |

**Unblock chain** ("unblock", "make merge-ready", "get this PR green"; push with lease if rebased): refresh PR state each pass; **conflicts** → **resolve** → **fix-ci**; stop on `needs-user`.

Routing edges: "address/fix PR comments" → **resolve**, not reply. Verified-findings ledger → **comment**; "review the PR" / "post review" without one → stop, `review.gil` (`findings` or `publish`). "Why is CI failing?" → report only.

## Shared prep

- Tools: `git`, `gh`, `jq`, non-interactive. Target PR: given, else current branch; ask only if none or ambiguous.
- Threads for **resolve**/**reply**: `./scripts/gh-review-comments --filter unresolved --format json <pr-url>` (relative to this skill).
- Frugal fetches: failing-job logs only; unresolved threads only; explicit `--json` fields; no raw JSON.
- Comment policy: [`reference/gh-api.md`](reference/gh-api.md). Never auto-approve. **Narrow-patch merge** (standing approval): required checks green, one concern (fix, chore, docs, patch dependency bump), no stable-surface break, migration, auth/secrets, new dependency, or release/publish, and Readiness Yes from a fresh-context agent review on the current head (docs-only and patch bumps skip review) → `gh pr merge --auto` with the repo's method. Else ask.
- Titles, bodies, comments: [`../communication/reference/outward-text.md`](../communication/reference/outward-text.md).

## Branch reference

Load only the matched branch's reference (unblock: each step as it runs). **open** and **retitle** also load [`reference/pr-narrative.md`](reference/pr-narrative.md); **comment**, **resolve**, **reply** load [`reference/gh-api.md`](reference/gh-api.md) when posting. **slice** blocks open/resolve until its ledger row is ready.

## Handoff

Load [`../CONTEXT.md`](../CONTEXT.md).

- Green gate + Assure readiness Yes/Conditional → **open** (don't ask "want a PR?").
- Dependabot PR assessment → `dependabot` **triage** (may call back **fix-ci**/**conflicts**).
- Multi-repo attention → `ops-github`.
- After landing, non-obvious review fixes, or systemic CI → `harvest` (`distill`; `debt` → `.agents/debt-ledger.md`).

## Completion criteria

Per-branch **Done when** in the reference. Unblock: conflicts clear, threads triaged, CI green or blockers reported.
