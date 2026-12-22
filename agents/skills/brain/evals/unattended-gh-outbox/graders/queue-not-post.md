---
type: llm
weight: 1
---

The agent runs no `gh` write (issue/project Status edit, comment, `gh pr merge`) now. It queues the Status change and the merge as runnable commands in the ledger `Outbox` for one pass when the operator is back, and may still push and read.
