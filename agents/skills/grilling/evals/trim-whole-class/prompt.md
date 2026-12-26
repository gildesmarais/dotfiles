---
name: trim-whole-class
tags: [grilling, scope]
runs: 1
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

/grilling Our Claude Code settings ask before these commands: `gh issue comment`, `gh pr comment`, `gh pr review`, the Jira comment tool, `gh release create`, `git reset --hard`. I want to drop the ask on `gh issue comment` because it stalls unattended runs. Ask me the next round, in text, with your recommendations.
