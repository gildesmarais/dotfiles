---
name: ticket
description: >-
  Investigate, challenge, implement, or create a ticket (Jira or GitHub issue),
  groom a backlog/board, sync status after a PR, and close out delivered work. Use for ticket URLs/keys,
  incoming-ticket challenge, follow-ups under an epic, backlog cleanup, post-PR
  handoff, delivery close-out.
---

# Ticket

## Pick branch

| Branch              | Signals                                                    |
| ------------------- | ---------------------------------------------------------- |
| implement (default) | Jira key/URL (`ABC-123`) or GitHub issue URL/`#N`          |
| challenge           | review / gate an incoming ticket; `ops-github` ticket item |
| intake              | delta sweep of assigned + incoming tickets for `/ops` or `/ticket intake` |
| create              | "file a ticket", follow-up under an epic                   |
| groom               | backlog/epic cleanup, reparent orphans, board sync         |
| Post-PR sync        | ticket has a new PR URL; "open PR + move to review"        |
| close-out           | work merged or cut: report value up                        |

## Shared prep

- **Tracker:** `<project>/.agents/tracker.md` (`kind: jira|github`, status names, link types, epic/parent field, team channel, portfolio link type) wins, else discover (never hardcode); unclear kind → infer, else ask once, never guessing across orgs. Load only the matching adapter ([`reference/jira.md`](reference/jira.md) | [`reference/github.md`](reference/github.md)); it owns every tracker call.
- **Fetch:** fields, parent/epic, links, comments, attachments, linked docs in parallel; never ask to restate; mark assumed AC.
- **Product gate:** non-trivial user-facing scope → `product-owner` `gate`; continue on Build Now only. Multi-slice / UX-mandated AC → `product-owner` `story-slice` → `$dev` `plan`. Skip bug fix/refactor/infra.
- Observability/security cues, Assure, phase commits, land: `$dev` Shared prep + Handoff via **Handoff load** ([`../CONTEXT.md`](../CONTEXT.md)).

## Branch reference

Load only the matched: [`challenge`](reference/challenge.md), [`intake`](reference/intake.md), [`groom`](reference/groom.md), [`close-out`](reference/close-out.md).

### implement

Fetch ticket + observability evidence, read code; gate → `$dev` `plan` → fresh branch `TICKET-ID-short-kebab-summary` → `$dev` `implement` → Handoff. PR ask → `pull-request` `open` → Post-PR sync. Interrupt only for real ambiguity or missing access.

### create

- Draft from code evidence; match type (story/task/bug) to the ask; don't implement unless asked.
- Parent under the named epic; verify; transition out of unhelpful defaults (On Hold → Ready) unless asked to hold.
- Link predecessors with the project's exact link type.
- Epic/parent has start/due dates and its portfolio link where one exists.

### Status lifecycle

List available status changes first; apply if unambiguous, else ask once. Targets: created → **Ready** (or equivalent); started → **In Progress** only if asked or workflow-used; PR opened → **Ready for Review** (else `In Review`/`Code Review`, else ask); Done / Won't Do only as requested; a merge sets Done only via GitHub's closing keyword.

Before closing as Done/duplicate/superseded (incl. completed epic/idea): comment a redirect naming the canonical target and team channel (Shared prep); close with the matching reason, hidden from grouped views.

### Post-PR sync

After `pull-request` `open`: sync per Status lifecycle and adapter; comment PR URL + branch if comment tools exist (transition regardless). Report ticket ID, status, PR URL; on failure, list status changes.

## Handoff

`$dev` Handoff plus: branch, commands run, PR URL, ticket status, residual risks. Unavailable skill → say so; continue locally.

## Completion criteria

- challenge, groom, intake, close-out: per their reference.
- implement: `$dev` plan emitted; delivered per `$dev`; ticket synced if PR opened.
- create: issue created; parent/epic verified; links and status correct.
- Post-PR sync: synced (or status changes listed) and reported.
