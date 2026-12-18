# Harvest inbox: operator corrections → rules

Decided 2026-12-18 (grilling). Goal: a correction made once never recurs.

## Settled

- **Job:** stop repeat corrections; success = a class with a rule never recurs, proven by an eval case that fails before the rule and passes after.
- **Source:** Brain runs and direct sessions, one entry.
- **Capture:** in the reply that reports a task done; the Brain at Project done from its ledger `Decisions`.
- **Store:** one global inbox `~/.local/state/harvest/inbox.md`; format owned by `harvest/reference/distill.md` **Inbox**.
- **Always-on:** one sentence in `claude/CLAUDE.md`.
- **Distill:** offered at 3+ lines; the operator picks; no agent edits a skill from a candidate.
- **After distill:** accepted lines deleted; rejected moved to `inbox-archive.md` with a reason.
- **Evals:** behaviour-changing rules only, one case from the real session; run only the touched skill's suite.

## Rejected

- Ask before quit: impossible; `SessionEnd` hooks can't block exit and their output is discarded.
- `Stop` hook per turn: fires on every response, not at quit; noise and turn cost.
- Capture at the correction itself: superseded by task-done capture, which every session reaches.
- Per-repo inbox or Brain-ledger-only: scatters skill lessons, misses direct sessions.
- Weekly scheduled distill: spends tokens on thin inboxes.
- Eval for every rule: upkeep and judge cost without behaviour to test.
- Skill-store-only scope; "more harvest commits" or "fewer brain edits" as metrics: churn-rewarding or confounded.
