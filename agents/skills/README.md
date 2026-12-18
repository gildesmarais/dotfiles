# Skills

Personal product + engineering skill store: domain routers (Build entry: `dev`), Solution craft (`architecture`), thin language adapters/overlays. Vocabulary: [`CONTEXT.md`](CONTEXT.md).

## Install

```sh
npx skills add gildesmarais/dotfiles/agents/skills -g -a claude-code -a codex -y
```

Requires Node.js and GitHub access. Verify: `npx skills list -g`. Browse: `--list`. Project-level: omit `-g`. Specific skills: `--skill <name>` (repeatable). This machine: `rcup` — see [Operate the store](#operate-the-store). CLI: [vercel-labs/skills](https://github.com/vercel-labs/skills).

## Domain map

| Domain          | Job                     | Skill(s)                                                                                                                                                                                    | Primary branches                                                                                                                                                                                                                                                                                         |
| --------------- | ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Intent**      | Fuzzy need → work       | [`ops`](ops/), [`triage`](triage/), [`ticket`](ticket/), [`ops-github`](ops-github/), [`ops-chore`](ops-chore/), [`ops-slack`](ops-slack/)                                                  | `ops` setup \| start \| brief \| wake \| act \| wrap; `triage` `intake` (+ playbooks); `ops-github` setup \| tick \| act \| review; `ticket` `implement` \| `challenge` \| `intake` \| `create` \| `groom` \| Post-PR sync \| `close-out`; `ops-chore` presets `quick` \| `post-deploy` \| `full`; `ops-slack` `digest` |
| **Product**     | Admit/defer scope       | [`product-owner`](product-owner/)                                                                                                                                                           | `gate` (default); `story-slice`; `rebaseline`                                                                                                                                                                                                                                                            |
| **Solution**    | How the system works    | [`architecture`](architecture/); [`docs`](docs/) `architecture` (verify-only) · `evidence`; `dev` `plan`                                                                                    | `philosophy` \| `deep-modules` \| `refactor-types` \| `refactor-boundaries` \| `performance` \| `design-patterns`; survey: `structure-survey`                                                                                                                                                            |
| **Build**       | Change the codebase     | [`dev`](dev/); adapters [`ruby-dev`](ruby-dev/), [`rust-dev`](rust-dev/), [`swift-dev`](swift-dev/), [`typescript-dev`](typescript-dev/); overlay [`ruby-on-rails-dev`](ruby-on-rails-dev/) | `plan` \| `implement`; classify: surgical \| design                                                                                                                                                                                                                                                      |
| **Assure**      | Safe to merge?          | [`review.gil`](review.gil/)                                                                                                                                                                 | `findings`, `publish`, `quality` (lenses: tests, perf, security, legacy)                                                                                                                                                                                                                                 |
| **Ship**        | Land on mainline        | [`pull-request`](pull-request/)                                                                                                                                                             | PR: open, slice, retitle, comment, reply, resolve, fix-ci, conflicts (+ unblock); Dependabot assess; release notes                                                                                                                                                                                       |
| **Explain**     | Humans understand state | [`communication`](communication/), [`docs`](docs/)                                                                                                                                          | see skill branches                                                                                                                                                                                                                                                                                       |
| **Decide**      | Stress-test choices     | `grilling` (fork of mattpocock/skills, MIT); `product-owner` Forced Challenge                                                                                                               | —                                                                                                                                                                                                                                                                                                        |
| **Harvest**     | Learning & debt loop    | [`harvest`](harvest/)                                                                                                                                                                       | `distill` (default); `debt`; `trim`                                                                                                                                                                                                                                                                      |
| **Orchestrate** | Long-running delivery   | [`brain`](brain/)                                                                                                                                                                           | `consult` (default); `orchestrate` (Hands via `$dev`; live backlog)                                                                                                                                                                                                                                      |

## Roles

Each skill is a role on one team; each procedure has one owner. The Brain leads and wears the PO and architect hats itself (judgment, no code); the other roles are Hands.

| Role          | Skill            | Owns                                                        |
| ------------- | ---------------- | ----------------------------------------------------------- |
| Lead          | `brain`          | contract, backlog, delegation, verification                 |
| Product owner | `product-owner`  | what to build, value, order                                 |
| Architect     | `architecture`   | system shape, seams, ownership                              |
| Engineer      | `dev`            | the change, gates, phase commits, clean tree                |
| Reviewer      | `review.gil`     | safe to merge                                               |
| Release       | `pull-request`   | open, CI, merge, after-merge cleanup                        |
| Tracker       | `ticket`         | ticket status, board, delivery close-out                    |

## Optional packs (not OS SoT)

Third-party skills: [skills.sh](https://skills.sh/). `grilling` started there and now lives here as a fork.

## Compose / handoffs

Build path: `$dev` ⇄ `architecture` → `review.gil` → `pull-request`; `$dev` is the only Build entry. Each skill's `## Handoff` owns its edges; handoff DTOs (Delivery Ledger, Triage Ledger, Ops Ledger) are defined in [`CONTEXT.md`](CONTEXT.md) or the owning skill. `README.md` is not installed by `rcup`.

- **Product before scope** — features and tickets pass `product-owner` `gate` before `$dev plan`; bug fix, refactor, infra skip it. Incident without a ticket → `triage` first. Craft skills never answer "should we build X?".
- **Plans → `$dev plan`** — each todo names files, one gate, a Conventional Commit message; executed via [`dev/reference/plan.md`](dev/reference/plan.md).
- **Assure → Ship** — `findings` never posts; `publish` stays in `review.gil`; a verified ledger goes to `pull-request` `comment`. `ops-github` mutates only via whitelist/`act` and Hand briefs — never edits tracked files itself.
- **Explain → docs** — `communication` → `docs` `editor`; never reverse.
- **Overlays via `$dev`** — `ruby-on-rails-dev` with `ruby-dev`.
- **Orchestrate above Build** — multi-repo or long-running → `brain` (bare `/brain` consults read-only; a named goal orchestrates); it briefs Hands that load `$dev` `implement`, verifies their gates, commits; the Brain never writes code.
- **Harvest loop** — `review.gil` / `pull-request` → `harvest` → rules or `.agents/debt-ledger.md` → `product-owner` Health Capacity Budget.

## Authoring laws

- **One router per domain**; branches are verb-paths with progressive load. Route on clear signals; ask only when signals are absent or contradictory.
- **Freeze the router** — harvest via sparse-promote into `reference/<branch>.md`; edit `SKILL.md` only when the contract is wrong.
- **Thin `*-dev`** — craft in `architecture`; classify / validation / phase commits in `$dev`; overlays are deltas only.
- **Proliferation guard** — new top-level skill only if it cannot be a branch of an existing router. Runtime route table stays in `dev/SKILL.md`.
- **No compat shims** — cut over; delete the old path.
- **Tokens are the currency** — single ownership, bounded Markdown DTOs for handoffs, no intermediate prompt layers; every spawn names its model tier.
- **Invocation** — new skills default to `disable-model-invocation: true` unless they are an ambient router.

Router shape: `## Pick branch` → `## Shared prep` (omit when empty) → `## Branch reference` → `## Handoff` → `## Completion criteria`; relative `reference/*.md` links; unnumbered `##` headers. Spec: [agentskills.io](https://agentskills.io/). Repo-only notes: [`skill/authoring/`](../../skill/authoring/) — never cite from installed skill routers.

## Operate the store

Git-tracked `agents/skills/<name>/` is SoT. `rcup` installs file-level links into `~/.agents/skills/<name>/`. Claude Code only reads `~/.claude/skills`, so `claude/skills/<name>` (relative symlink into the store) makes `rcup` install there too; `skill promote` / `rename` maintain it and `skill lint` enforces it. `CONTEXT.md` gets the same entry. `architecture/reference/axioms.md` (architecture) and `communication/reference/outward-text.md` (anything published) are the always-on rules: each host points at that one file (Claude: `@~/.agents/skills/<skill>/reference/<file>.md` in `~/.claude/CLAUDE.md`), never a copy. Skills that publish (`brain`, `pull-request`, `communication`) cite it too, so no single router is its only entrypoint. Keep `SYMLINK_DIRS` unset for `agents` / `agents/skills` / `claude`. After clone/pull, promote/rename, or `backfill`, run `rcup` (or topgrade `RCM: rcup`).

`rcup` installs `CONTEXT.md` so `../CONTEXT.md` citations resolve; keep `README.md` in `rcrc` `EXCLUDES`; never exclude `CONTEXT.md`. External `npx skills` installs may lack `CONTEXT.md` — fall back to [conventionalcommits.org](https://www.conventionalcommits.org/) v1.0.0 plus the `$dev` phase-commit law.

| Command                 | Role                                                                  |
| ----------------------- | --------------------------------------------------------------------- |
| `skill list`            | List non-hidden store skills                                          |
| `skill doctor`          | Report `ok` / `drift` / `home-only` / `broken` / `orphan` per root    |
| `skill lint`            | Word ratchet, 100-line cap, router shape, link graph, duplicates      |
| `skill prune`           | Remove orphan rcup links under `~/.agents` and `~/.claude` skills     |
| `skill backfill <name>` | Copy drifted real files from `~/.agents/skills/<name>` into the store |

Behavior evals live in `<skill>/evals/` (not installed, not linted). Run one skill's suite before committing a behavior change: `cd agents/skills/<skill> && claude plugin eval . --no-publish --ablation none --trust-plugin --judge-model opus` (add `--allow-tools Bash` for cases that use the shell). Cases come from real operator sessions; add one when a session shows a regression.
| `skill promote <name>` | Move `<project>/.agents/skills/<name>` into the store |
| `skill rename <old> <new>` | Rename in the store |
| `rcup` | Install store skills into `~/.agents/skills` and `~/.claude/skills` |

`drift` on `~/.agents/skills` → `skill backfill <name>` → `rcup`; `claude:<name> drift` → copy local edits into the store and remove extra files, then `rcup` (`rcup` overwrites replaced links and keeps extra files; `backfill` never reads `~/.claude/skills`). `orphan` → `skill prune`. Project drafts: `<repo>/.agents/skills/<name>/`.
