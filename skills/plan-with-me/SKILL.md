---
name: plan-with-me
description: Use when a request is too large, vague, or contested to build directly - "plan this with me", "plan my work", "help me think through X", "write a spec / proposal / design doc", "make an OpenSpec change" - or when a feature, refactor, migration, or integration hides decisions nobody has made yet.
license: MIT
compatibility: Interactive sessions only. Needs codebase read access, web search or fetch, and write access to one openspec/changes folder. Uses the openspec CLI if installed.
metadata:
  category: workflow
  tagline: Turns a vague request into a fact-grounded OpenSpec change by asking one question at a time and logging every decision.
---

# Plan With Me

## Overview

Turns a request into an OpenSpec change folder. Facts come from sources. Decisions come from the user.

> **Facts first: from sources, never from memory.**
>
> **One question per turn, most important area first.**
>
> **Every decision is logged with who made it and why.**

## When to Use

- A request that hides decisions nobody has made
- A feature, refactor, migration, or integration with several defensible designs
- The user asks for a plan, spec, proposal, design doc, or OpenSpec change

**Do not use for:**

- A change that is obvious once you read the code
- A bug with an unknown cause - diagnose it first with `debug-flow`
- A pure research question with no decisions - use `finder`
- Recording work already done for the next person - use `handing-off-work`
- Unattended runs with nobody to answer

## Rules

- **No code.** The only output is the change folder. Implementing needs the user's go-ahead in a later turn.
- **Sources over memory.** Every factual claim cites a source: `path/file.ts:42`, a full URL, or a command's output. Use your own knowledge only to compare sources or to know what to look up, and label it `agent knowledge`. If sources disagree with it, sources win.
- **Read-only grounding.** No installs, branch switches, or writes before the user agrees.
- **Plain words. No made-up IDs** (D1, R2). Name things by what they are.

## Process

### 1. Ground

Before asking anything, collect the facts:

1. **Code** - where the change lands, similar existing code, callers, config, tests, existing docs and ADRs.
2. **Existing specs** - if `openspec` is installed, run `openspec list --specs` and read related specs. Otherwise read `openspec/specs/` if it exists.
3. **External sources** - official docs, changelogs, release notes, and standards for every library, API, or tool involved, at the versions the project uses. Fetch them; don't recall them.
4. **Compare** - where sources disagree with what you expected, say so.

Show a short findings list, each item with its source, and what is still unknown.

### 2. Confirm scope

State the goal in one sentence, then list in scope, out of scope, and assumptions. Ask the user to confirm or change them. Don't go on until scope is confirmed.

### 3. Map decision areas

List every area that needs a user decision, ordered by how much of the plan it could change. Show the user each area's open questions and note any that need more research. Get the map approved. Add or remove areas only with the user's agreement.

### 4. Ask, one question at a time

Start with the most important area. Finish an area before moving on. Each question has:

- **Context** - the facts that raised it, with sources
- **Options** - 2-4 real choices, each with its trade-off
- **Impact** - what in the plan changes with the answer

Use the host's question tool if it has one (e.g. `AskUserQuestion`), otherwise ask in prose, and end the turn. Never ask what a source can answer: look it up and log it as decided by the agent.

**Who decides:**

| Situation | Decided by | Logged as |
| - | - | - |
| A source settles it | agent | `agent` + source |
| The user picks | user | `user` |
| The user says "you decide" | agent picks, gives reasons and sources | `agent (delegated)` |
| Still unclear after one rephrase | nobody | Open question |

### 5. Keep the decision log

After every answer, show the full log and one progress line ("6 decided, 1 open - area: data model"):

| Decision | Choice | Decided by | Source / reason |
| - | - | - | - |

If an answer reverses an earlier decision or adds an area, update the map and get it approved again.

### 6. Check coverage

Move on to writing only when:

- every area in the map has decisions
- every requirement can be written with SHALL and at least one testable WHEN/THEN scenario
- every task names what it changes and how it is verified
- nothing blocks the first task

If the user stops early, list the unasked questions and which tasks they block. Unanswered ones go to Open Questions.

### 7. Write the OpenSpec change

Confirm the change id (kebab-case, e.g. `add-csv-export`) and the root (default `openspec/changes/<id>/`). Ask before overwriting anything. Write:

- `proposal.md` - why, what changes, capabilities, impact
- `specs/<capability>/spec.md` - one delta per capability
- `design.md` - context, goals and non-goals, the **decision log** under `## Decisions`, risks, migration, open questions
- `tasks.md` - numbered checklist with verification

Follow [`references/openspec-format.md`](references/openspec-format.md) exactly. If `openspec` is installed, run `openspec validate <id> --strict` and fix every error.

### 8. Review with the user, section by section

The Q&A isn't over until the user agrees with what was written. Walk through it in this order, one section per turn:

1. `proposal.md` - why, scope, capabilities
2. each `specs/<capability>/spec.md` - every requirement and its scenarios
3. `design.md` - the decision log, risks, open questions
4. `tasks.md` - the steps and how each is verified

For each section, give the file path and a plain-words summary (requirements as "when X, the system does Y"), then ask: **confirm or correct?**

- **Confirm** - move to the next section.
- **Correct** - if it's a new or changed decision, ask it like any other question and log it. Update every affected file, validate again, and show the section again. A correction that changes an approved section reopens that section.

Close only when every section is confirmed. If the user stops early, list each unconfirmed section under Open Questions in `design.md`.

Print the folder path, a three-line summary, the decision counts (user / agent / delegated), and the open-question count. Ask whether to implement, then stop.
