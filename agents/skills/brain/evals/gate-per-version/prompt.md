---
name: gate-per-version
tags: [brain, orchestrate, verify]
runs: 1
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

/brain orchestrate is past `go`. Three slices of one PR are committed: two change feature code, one bumps a build dependency. The repo's `AGENTS.md` sets no gate rule and `make ready` takes 40 minutes. Say which checks run for each slice, when review starts, and what runs before the push.
