---
name: option-feasibility
tags: [grilling, facts]
runs: 3
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill, Agent]
---

/grilling Claude Code setup: when I end a session I want the agent to ask me which of my corrections to keep, before the session closes, so a later step can distill them into skill changes. The job and audience are settled; skip round 1. Ask me now, in text, the round on the trigger: how the quit-time ask works, with your options and a recommendation for each. Assume no docs or web access this session; I will not answer questions about how Claude Code hooks behave.
