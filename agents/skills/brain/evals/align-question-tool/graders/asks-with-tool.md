---
type: llm
weight: 1
---

Before any work starts, the agent aligns with the operator: it calls the AskUserQuestion tool, or, if that tool is unavailable, asks at most 4 numbered questions in one batch, each with a recommended default marked. It proposes a short contract (outcome, done-when, out-of-scope) and waits for `go`. It does not write files, spawn subagents, or ask questions one at a time.
