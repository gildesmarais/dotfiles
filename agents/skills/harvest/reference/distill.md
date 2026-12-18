# Distill

## Mantra standard

What a skill line must earn: [`trim.md`](trim.md). Preventive Mantra form (`SKILL.md`), 1–2 sentences. Reject incident writeups, stack traces, debug stories, platitudes. Skill edits are clean cutovers: delete superseded aliases and compat wrappers.

## Scope filter

| Scope           | Condition                                                 | Transform                                  | Destination                                                    |
| --------------- | --------------------------------------------------------- | ------------------------------------------ | -------------------------------------------------------------- |
| Project-local   | This repo's scripts, internal API, build tool             | Keep exact paths, flags, names, invariants | `<project>/AGENTS.md` or `<project>/.agents/rules/*.md`        |
| Global arch     | Seam leakage, dual ownership, type modeling, perf         | Strip repo nouns; language-free law        | `~/.dotfiles/agents/skills/architecture/reference/<branch>.md` |
| Global review   | Detection heuristic, security trap, test gap, dead compat | Inspection check / lens finding            | `~/.dotfiles/agents/skills/review.gil/reference/<lens>.md`     |
| Global language | Idiom, compiler quirk, gem/crate/package behavior         | Runtime-specific checklist item            | `~/.dotfiles/agents/skills/<lang>-dev/reference.md`            |
| Global workflow | Git, PR sizing, CI triage, branch hygiene                 | SDLC checklist item                        | `~/.dotfiles/agents/skills/<skill>/reference/...`              |

## Inbox

`~/.local/state/harvest/inbox.md`, one line per operator correction (reject, redo, amendment, or an interrupt answer off the default): `<date> · <repo> · <target skill or AGENTS.md> · <class> · <correction, one line, no quotes>`. Written when the task is reported done; the Brain writes its ledger's at Project done. At 3+ lines, that reply or the Digest offers one decision: distill now. A run groups lines by class and feeds the Procedure; accepted lines are deleted, rejected ones move to `inbox-archive.md` with a one-line reason. An accepted rule that changes behaviour gets one eval case from that session in `<skill>/evals/`; run only that skill's suite.

## Procedure

1. Draft the mantra.
2. Global arch / review: generalize (strip product nouns, paths, schemas, language APIs) → tag one primary branch/lens → net-zero sparse-promote into the matching `reference/*.md` Checklist or Anti-patterns only when judgment changes and nothing covers it → drop the rest. Cap ~10 candidates per event.
3. Other scopes: read the target fresh. Covered, near-clone, or too narrow → drop; else append to `## Checklist` or `## Anti-patterns`.
4. Cap: ≤3 promoted mantras per session unless the user asks for more.
5. Target at budget → promote only by replacing or deleting a covered or obsolete line in the same edit; run `skill lint`.
6. Global store edit → `skill doctor`, then `rcup` (drift → `skill backfill <name>` → `rcup`).
