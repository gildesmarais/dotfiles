---
name: bump-release-notes
tags: [dev, surgical]
runs: 1
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

/dev bump the pinned image of a self-hosted feed service from 1.4 to 1.6 in our compose file. The 1.5 release notes say the config file moved to config.yml and feeds now live in a mounted feeds directory. No repo is checked out here: describe, without searching files, the exact edits your change makes.
