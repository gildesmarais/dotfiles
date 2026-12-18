---
name: grilling
description: Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases.
---

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

## Rounds

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the whole frontier in one round: number each question and give your recommended answer. Then wait for the user's answers before the next round.

**Fly high first.** Round 1 settles the job: what it is for, whom it serves, what done looks like. Mechanics (copy, layout, flags, file placement) wait until the job is settled. When the user reframes upward ("is this page needed at all?"), drop the frontier beneath the reframe and rebuild it.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

When an ask-question tool is available (such as `AskUserQuestion`), run each round through it: at most 4 questions per call, the recommended option first and marked "(Recommended)", short options so the user can type the rich answer as Other. Ask the rest of the frontier in the next call. The text format is the fallback:

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

Word each question so "yes" accepts your recommended answer.

## Questions

Ask only real forks. A decision no reasonable owner would dispute goes into one **Defaults I'll take** list shown with the round, one line each, which the user can veto by reply; it is stated, never silently assumed.

Recommend the smallest option that does the job, and offer "drop it" when not building it is plausible. Users override toward simpler far more often than toward more, so extra machinery (markers, compat layers, new files, split PRs) needs a stated reason.

Every question that asks the user for a fact only they hold (what happened, what was measured, what a document says) offers **N/A**: "can't say, or can't back it". N/A means the claim softens or goes; never fill the gap with a guess.

## Facts

Finding _facts_ is your job, never the user's. When a frontier question needs an environment fact (filesystem, tools), dispatch a fresh-context sub-agent to find it; never ask the user for what you can look up. Don't block: a running exploration is an unsettled prerequisite, so only downstream questions wait; ask the rest now. The _decisions_ are the user's: put each to them and wait.

Every fact a question body states was verified this session (code read, command run, page rendered) and names its source; a grep hit is a lead, not a fact. Verify each option is feasible on the platform (hook, API, tool); drop one that cannot work or whose feasibility you cannot verify, never offering it caveated.

## Done

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.

Then record the settled decisions, and each rejected option with its one-line reason, where the repo keeps decisions (ADR, design-system doc, `AGENTS.md`); ask where when it has none. Later sessions read it instead of reopening the question.
