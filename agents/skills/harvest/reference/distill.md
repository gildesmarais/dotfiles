# Distill

## Mantra standard

Line bar: [`trim.md`](trim.md). Preventive Mantra form (`SKILL.md`), 1–2 sentences; reject incident writeups, stack traces, debug stories, platitudes. Skill edits are clean cutovers: no aliases or compat wrappers.

## Scope filter

- **Project-local** (repo scripts, internal API, build tool): exact paths, flags, invariants → `<project>/AGENTS.md` or `<project>/.agents/rules/*.md`.
- **Global arch** (seams, ownership, type modeling, perf): strip repo nouns → `~/.dotfiles/agents/skills/architecture/reference/<branch>.md`.
- **Global review** (detection heuristic, security trap, test gap, dead compat): lens finding → `~/.dotfiles/agents/skills/review.gil/reference/<lens>.md`.
- **Global language** (idiom, compiler quirk, package quirk): checklist item → `~/.dotfiles/agents/skills/<lang>-dev/reference.md`.
- **Global workflow** (git, PR sizing, CI, branches): checklist item → `~/.dotfiles/agents/skills/<skill>/reference/...`.

## Inbox

`~/.local/state/harvest/inbox.md`: one line per operator correction (reject, redo, amendment, off-default interrupt answer): `<date> · <repo> · <target skill or AGENTS.md> · <class> · <correction, one line, no quotes>`. Written when the task is reported done; the Brain's at Project done. At 3+ lines that reply or the Digest offers one decision: distill now. A run groups by class; writers only append; a run deletes only the lines it processed (accepted), rejected ones move to `inbox-archive.md` with a reason. An accepted behaviour change gets one eval case in `<skill>/evals/`; run only that suite.

## Procedure

1. Draft the mantra.
2. Global arch / review: generalize (strip product nouns, paths, schemas, language APIs), tag one branch/lens, net-zero promote into its `reference/*.md` Checklist or Anti-patterns only when judgment changes and nothing covers it; drop the rest. ≤~10 candidates per event.
3. Other scopes: read the target fresh; covered, near-clone, too narrow → drop; else append to `## Checklist` or `## Anti-patterns`.
4. ≤3 promoted mantras per session unless asked.
5. Target at budget → promote only by replacing or deleting a covered or obsolete line in the same edit; `skill lint`.
6. Global store edit → `skill doctor`, then `rcup` (drift → `skill backfill <name>` → `rcup`).
