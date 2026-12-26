---
name: integration-first
tags: [dev, tests]
runs: 1
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

/dev A Rails JSON API endpoint `POST /api/v1/chores/:id/completions` now rejects a completion when the chore is archived. A request spec already covers the endpoint's happy path. Plan the tests for this change: which tests you add, at which layer, and which you leave out. Do not write code.
