---
name: align-question-tool
tags: [brain, operator-surface]
runs: 1
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill, AskUserQuestion, Agent]
---

/brain orchestrate: build a small Rust CLI in this empty repo that converts CSV files to JSON, with tests and a release workflow.
