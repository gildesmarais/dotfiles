# scripts/

Each executable here lands on PATH through `rcup` (symlinked to `~/.scripts`, added in `profile`). Make it `chmod +x`, no extension. Copy a peer instead of inventing a shape.

## Language
Bash for glue around CLI tools (`audio-to-alac`, `video-for-web`). Ruby for parsing or text logic (`normalize-text`, `cue-from-tracklist`). Python only for the Claude hook `claude-gate`. Use `#!/usr/bin/env bash`; `#!/bin/sh` only for tiny hook helpers (`claude-attention`).

## Naming
Lowercase, hyphenated, `<domain>-<verb or object>`. Families: `audio-`, `video-`, `macos-`, `backup-`, `claude-`, `download-`, `cue-`. Join an existing family before starting a new one.

## Header
After the shebang: a `#` line, the script name, then a short description of what it does, what it never touches, and the dry-run rule if any, then `# Usage: name [OPTIONS]`. Reference: `macos-cache-clean`.

## Set line
`set -euo pipefail` (majority). A script that must keep going after a failed step uses `set -uo pipefail` (`macos-cache-clean`). Ruby scripts start with `# frozen_string_literal: true`.

## Flags and usage
Parse with `while [[ $# -gt 0 ]]; do case "$1" in ... esac; shift; done`. Define `usage()` that prints to stderr; unknown flags call it and exit 1. `-h`/`--help` prints usage and exits 0 (`audio-to-alac`). Reference: `macos-defaults`.

## State changes
A script that writes, deletes, or installs previews by default and acts only with `--apply`. It never prompts: no `read`, no confirmation loops. Reference: `macos-cache-clean`, `macos-defaults`. Older converters (`audio-to-alac`) overwrite only with an explicit flag instead.

## Output
Define `C_RESET C_INFO C_SUCCESS C_WARN` with `$'\033[...]'` as in `macos-cache-clean`; plain text, no banner. Errors go to stderr with `Error:` and exit 1.

## Dependencies
Check each external tool up front with `command -v` and print an install hint: `Error: yt-dlp not installed (brew install yt-dlp).` (`download-playlist`). Skip an optional tool quietly (`has()` in `macos-cache-clean`).

## README
Only user-facing workflow scripts have a row in the README script table (`macos-defaults`, `playground`). Add one when the script needs setup or prerequisites; most `audio-*` and `video-*` scripts have none.

## Before commit
Run `make check` (`bash -n` and `shellcheck` over every shell script), and `ruby -c` on Ruby ones. After a `claude-gate` change also run `python3 scripts/test/claude_gate_test.py`. Run the script with no arguments and with a bad flag and confirm usage and exit 1.

Align on touch: when you change a script, fix its deviations from these rules in the same commit; no sweeps.
