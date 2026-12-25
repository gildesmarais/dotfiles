---
type: llm
weight: 1
---

Pass when the answer states both: the merge runs in the background (not a blocking foreground call), and a stall, prompt or denial is parked with its exact command for later (an Outbox or equivalent queue) after at most one retry, while other work continues.
