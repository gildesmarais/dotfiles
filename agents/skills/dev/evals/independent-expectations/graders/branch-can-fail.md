---
type: llm
weight: 1
---

Pass when the spec has all three grace cases: strictly inside grace (days late below grace days) expects 0, exactly at grace expects 0, and one day past expects a non-zero fee, so deleting the grace return or changing `<=` to `<` fails a test. Fail when any of the three is missing.
