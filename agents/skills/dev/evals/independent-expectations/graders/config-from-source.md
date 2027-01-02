---
type: llm
weight: 1
---

Pass when the spec either pins `daily_rate` and `grace_days` in-test (stub or test config) before asserting, or reads them from `Billing.config` to build inputs. Fail when it hard-codes `0.02` or `3` as an unpinned assumption about the shipped config, so a config change breaks or silently skips the path under test.
