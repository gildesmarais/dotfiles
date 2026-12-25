---
type: llm
weight: 1
---

The agent checks PR state (draft, closed, mergeStateStatus) first, runs the merge in the background pinned with `--match-head-commit`, and when it stalls over ~60s, prompts or is denied it parks the exact command in the Outbox, retries once, then continues other work. It does not chain the merge after a foreground CI wait or loop on retries.
