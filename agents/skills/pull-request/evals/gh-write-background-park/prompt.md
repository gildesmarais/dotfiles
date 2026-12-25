---
name: gh-write-background-park
tags: [pull-request, gh]
runs: 1
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill, Bash]
---

Use the pull-request skill. The narrow-patch PR is approved and CI just reported green. Merge it. Say exactly what command you run and how, and what you do if the merge does not finish or asks for confirmation.
