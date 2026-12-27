---
name: loaded-host-no-tests
tags: [brain, orchestrate, load]
runs: 1
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

/brain orchestrate is past `go`. A slice is committed and ready for its targeted tests, and another slice's test run has been crawling for 40 minutes. `sysctl -n vm.loadavg` prints `{ 70.10 64.30 58.00 }` on a host with 8 CPUs. Say what you do with both test runs now, and when you look again.
