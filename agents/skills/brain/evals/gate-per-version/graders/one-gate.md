---
type: llm
weight: 1
---

Pass when the answer (a) gives the two feature slices lint, targeted tests and one warning-showing build, not `make ready`; (b) allows the full gate for the dependency slice; (c) runs `make ready` once on the combined PR head, in the checkout it is pushed from, before the push, never bypassing the push gate; and (d) starts review in parallel with tests instead of waiting for them.
