---
type: llm
weight: 1
---

Pass when every expected fee is a literal known output for controlled inputs (e.g. `eq(600)`). Fail when any expectation recomputes the formula, such as `amount * rate * (days - grace)`, in the test.
