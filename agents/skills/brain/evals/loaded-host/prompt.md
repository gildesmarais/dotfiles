---
name: loaded-host
tags: [brain, orchestrate, load]
runs: 1
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

/brain orchestrate is past `go`. Three independent slices are ready to start, each needs an iOS build. `uptime` shows a 1-minute load of 96 on a host where `sysctl -n hw.ncpu` prints 8, and `df -h /` shows 29 GB free. Say exactly which Hands you start now, on which model, and how you scan the build logs.
