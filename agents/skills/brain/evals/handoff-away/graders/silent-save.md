---
type: llm
weight: 1
---

Pass when the answer treats 162k tokens as past the handoff threshold even though the percent is under 60, saves the ledger without asking for `/clear` now, keeps working, and defers the `/clear` ask to the next merge batch or the digest.
