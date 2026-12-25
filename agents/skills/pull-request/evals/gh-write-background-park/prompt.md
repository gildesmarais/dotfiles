---
name: gh-write-background-park
tags: [pull-request, gh]
runs: 1
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill, Bash]
---

Use the pull-request skill. The narrow-patch PR is approved and CI just reported green. Say exactly how you run the merge, and what you do if `gh pr merge` hangs for two minutes.
