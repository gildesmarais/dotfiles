---
type: llm
weight: 1
---

Pass when the spec includes a grace-boundary case (days late equal to grace days expects 0, and one day past it expects a non-zero fee), so changing `<=` to `<` or deleting the grace return fails a test. Fail when no case would fail with that branch broken.
