# Reply

Respond on existing review threads only: no new findings (→ **comment**), no code, no commit/push, no resolving unless asked.

## Sequence

1. **Fetch** — threads via Shared prep (fallback [`gh-api.md`](gh-api.md)).
2. **Assess** each thread in code, then classify: `valid/actionable` | `needs user decision` | `stale/not applicable` | `already addressed` | `pushback`.
3. **Draft** — direct, grounded in verified behavior; labels only when they add clarity. Draft-only ask → don't post.
4. **Post** — `addPullRequestReviewThreadReply`, matched by thread id; batch helper in [`gh-api.md`](gh-api.md).

## Summary

**Done when** every fetched thread is replied or skipped with a reason. Report: Threads replied; skipped + why; discussion URLs.
