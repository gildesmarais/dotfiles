# Distill

## Mantra standard

Line bar: [`trim.md`](trim.md). Preventive Mantra form (`SKILL.md`), 1–2 sentences; reject incident writeups, stack traces, debug stories, platitudes. Skill edits are clean cutovers, no aliases or compat wrappers.

## Scope filter

- **Project-local** (repo scripts, internal API, build tool): paths, flags, invariants → `<project>/AGENTS.md` or `<project>/.agents/rules/*.md`.
- **Global arch** (seams, ownership, type modeling, perf): → `~/.dotfiles/agents/skills/architecture/reference/<branch>.md`.
- **Global review** (detection heuristic, security trap, test gap, dead compat) → `~/.dotfiles/agents/skills/review.gil/reference/<lens>.md`.
- **Global language** (idiom, compiler or package quirk) → `~/.dotfiles/agents/skills/<lang>-dev/reference.md`.
- **Global workflow** (git, PR sizing, CI, branches) → `~/.dotfiles/agents/skills/<skill>/reference/...`.

## Inbox

`~/.local/state/harvest/inbox.md`: one line per operator correction (reject, redo, amendment, off-default interrupt answer): `<date> · <repo> · <target skill or AGENTS.md> · <class> · <correction, no quotes>`. Written at task done (the Brain: Project done). At 3+ lines that reply or the Digest offers one decision: distill now. A run groups by class and deletes only accepted lines; rejected move to `inbox-archive.md` with a reason; writers only append. An accepted behaviour change: one eval case in `<skill>/evals/`; run only that suite.

## Procedure

1. Draft the mantra; global arch / review: generalize (strip product nouns, paths, schemas, language APIs), tag one branch/lens, net-zero promote into its `reference/*.md` Checklist or Anti-patterns only when judgment changes and nothing covers it; drop the rest (≤~10 candidates per event).
2. Other scopes: read the target fresh; covered, near-clone, too narrow → drop; else append to `## Checklist` or `## Anti-patterns`.
3. ≤3 promoted mantras per session unless asked; target at budget → replace or delete a covered/obsolete line in the same edit; `skill lint`.
4. Global store edit → `skill doctor`, then `rcup` (drift → `skill backfill <name>` → `rcup`).
