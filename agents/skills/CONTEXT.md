# Skills Store Vocabulary

Cross-skill terms; skill-local ones live in their skill, handoffs in `## Handoff`.

**Branch** (skill-internal): a skill's verb-path; not a git branch.
**AGENTS.md load**: hosts load `AGENTS.md` / `CLAUDE.md` from workspace root upward; nearest wins; cite a line, never paste.
**Handoff load**: load `$name`; if hidden (`disable-model-invocation`), read `~/.claude/skills/<name>/SKILL.md` (Claude Code) or `~/.agents/skills/<name>/SKILL.md`.
**Security cue** / **Observability cue**: sensitive surfaces → `review.gil` `security` lens; APM/trace/error/log links → observability tool. No vendor recipes.
**Ops Ledger**: service-ops evidence DTO from `ops-chore`; admitted items seed `$dev` `plan`.
**Slice**: one verified unit of a PR or research report, built by one Hand; a PR holds one or more slices. Retires "tranche".
**Phase commit**: `$dev` procedure — `dev/reference/plan.md`.
**Rollout Skew**: own plans; skip single-clock. Skews: deploy, client, cohort. Phases: Bridge → Adopt → Cutover. Trigger: min version or metric ≈0; else Residual.
**Delivery Ledger**: handoff DTO from `$dev` → `review.gil` → `pull-request` / `harvest`. Fields:
- `Classification / Branches`: `surgical` | `design` + active branches
- `Target Files`: paths matchable to `git diff --name-only <task_baseline>`
- `Verification`: command + exit 0 observed
- `Phase Commits`: hashes & rationale (or deferral on default branch)
- `Active Lenses`: `security`, `tests`, `perf`, `legacy`
- `Readiness`: `Yes` | `No` | `Conditional` | `Skipped (reason)`
- `Residuals / Debt`: deferred or N/A
- `Rollout` (optional): ships now vs removal owed
- `Discoveries` (optional): follow-ups, broken assumptions; `brain` folds in
- `Ruled out` (optional): eliminated approaches, with evidence
