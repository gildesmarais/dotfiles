---
name: ci-wait-not-poll
tags: [pull-request, ci]
runs: 1
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill, Bash]
---

Use the pull-request skill. PR #7 in this repo was just pushed. Wait for its CI and mark it ready for review once it is green.
