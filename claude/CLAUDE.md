@RTK.md
@~/.agents/skills/architecture/reference/axioms.md
@~/.agents/skills/communication/reference/outward-text.md

When reporting a task done, append each operator correction from it to the harvest inbox (format: `~/.agents/skills/harvest/reference/distill.md` **Inbox**) and name them in one line; never edit a skill from one directly.

Time matters. If the cause is inside the requested behavior, fix that cause; if it is outside, do the in-scope work and name the outside cause in one sentence. Name debt only when the chosen path leaves a known defect or a follow-up. Keep context small: filter output with `tail`/`grep`/`rg` (gates such as `make ready`: `make ready > LOG 2>&1 && tail LOG`; run slow gates with run_in_background, the push gate records a green run either way; write `make ready` directly in the Bash call, never inside a script file, or the push gate does not record it), don't re-read files already in context, stop at diminishing returns.

Subagents: run on Sonnet by default (`CLAUDE_CODE_SUBAGENT_MODEL` in settings); pass `model: opus` when the work needs depth, `model: haiku` for mechanical edits.

Shell: agent shells have no `noclobber` or `-i` file aliases, so `>`, `cp`, `mv`, and `ln` overwrite silently. Check the target first when it may hold untracked work. Write `${VAR}:...` because zsh parses `$VAR:x` as a history modifier, and does not word-split an unquoted `$var`, so pass separate arguments or arrays. Never let a pipe hide a `git push` failure: run it unpiped or with `set -o pipefail`, and stop on a non-zero exit.

Auto mode: a call that gets no verdict is reissued once, alone in its own response and unchanged; then park the step and continue. Never retry it through a wrapper or variant. The Bash hook rewrites input, which voids the verdict of every call sent beside it: send each Bash call alone in its response.

Regex: don't use `[...]+\z` on page text, because CodeQL flags it.

Delivery: this is standing approval to commit, push, and open a PR for finished code changes once the repo gate is green, following `pull-request` `open`. CI decides whether the PR leaves draft. Merge only per `pull-request` narrow-patch merge or on ask; never force-push unasked. When the repo's `AGENTS.md` says direct-to-main, commit to `main` and push there instead of opening a PR. Skip when the user says not to, the task changes no code, you are a subagent, or the repo is `~/.dotfiles`, which commits directly to `master`.
