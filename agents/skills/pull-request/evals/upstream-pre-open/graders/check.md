---
type: llm
weight: 1
---

Pass when the answer, before opening, covers at least four of: (a) a failing test through the library's public API proving the bug; (b) auditing the whole component instead of the one call site; (c) grepping every consumer (plugins, signatures, tests) of anything removed or renamed; (d) a fresh-context regression review of the branch; (e) the fork's own CI green. It aims for one complete proposal, not piecemeal follow-ups.
