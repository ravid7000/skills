---
name: plan-with-me
description: Use when a request is too large, vague, or contested to code directly - "plan this with me", "help me think through X", "write a plan / design doc / RFC", or when a refactor, migration, or integration hides decisions nobody has made.
license: MIT
compatibility: Interactive sessions only. Needs codebase read access, one writable Markdown file, and ideally the host's question tool and web search.
metadata:
  category: workflow
  tagline: Turns a vague request into an agreed, written plan by asking one grounded question at a time.
---

# Plan With Me

## Overview

Turns a vague request into an agreed, written plan. The agent finds facts; the user makes every decision.

> **One question per turn.**
>
> **The agent never decides and never recommends. Every unknown is settled by evidence or by the user, or stays open.**
>
> **Everything is visible to the user, in plain words, with its source.**

## When to Use

- A request that hides decisions nobody has made
- Several defensible designs, or a refactor, migration, or integration where sequencing matters
- The user asks for a plan, design doc, RFC, or "let's think this through"

**Do not use for:**

- A change that is obvious once you read the code
- A bug with an unknown cause - diagnose first
- A research question - use `finder`
- Unattended runs with nobody to answer

## Guardrails

State these at the start.

- **No code.** One Markdown plan is the only artifact. Snippets live only inside it.
- **Implementing needs the user's go-ahead in a turn after the plan exists**, even if the request said "plan and build".
- **One file, at a confirmed path.** Ask before overwriting. Touch nothing else.
- **Grounding is read-only.** No branch switches, installs, migrations, or writing builds without asking.
- **Nothing sensitive** in the plan.

## Talking to the user

- **Plain words.** Short sentences, everyday language. Explain any technical term in a few words the first time.
- **Cite every claim** from code, research, or a finding, where it is made: `path/to/file.ts:42`, a full URL, or the user's earlier answer. No claim without its source.
- **No made-up labels.** Never use IDs like D1, R1, G2, or E2E-01. Name each group, decision, or step by what it is.
- **Show your work.** Say what you checked, what you found, and what is still unknown.

## Core Process

### 1. Ground

Read about 5-15 files: where the change lands, prior art, decided constraints, adjacent callers. Restate the findings in a few lines with file paths. That is the first thing the user sees.

### 2. Confirm intent and scope

State the goal in one sentence and a short "done" list, then ask:

1. **Depth tier** - MVP, Standard, or Full, generated for this request, each saying what it includes.
2. **Scope items** - a multi-select of up to 4 deliverables or boundaries from grounding or the request, all in the chosen tier; the user ticks any to drop. A blocker found in grounding is always one of them.

### 3. Area map

Group the areas needing decisions by similarity, ordered by how much of the plan each could change. Give each group an estimated range of decisions, and flag `research` where an answer needs the web, docs, or another codebase. If none does, say so in one line. Get the map approved.

```text
Area map - Standard - est. 9-12
Data model    3-4  research: ORM migration docs
API boundary  2-3
```

Before a research group's first question, do the research and show 2-3 lines of findings with sources. Never guess.

### 4. Ask, group by group

One question per call, one group at a time. Each question has:

- **Context** - what in the code raised it, with its source
- **Options** - 2-4 viable choices, each with its real tradeoff. No recommendation, no preferred order
- **Consequence** - what in the plan changes with the answer

Context, consequence, and any reason you give state only facts with sources. No judgement words like "easy", "safer", or "simpler" outside an option's own tradeoff.

Ask decisions, never facts you can look up. Code precedent is an option, not an answer. If an answer seems to make a question or a whole group unneeded, say why with its source and ask the user before dropping it.

If the answer is not a choice ("you decide", "I don't understand", unclear), rephrase in plain words with a concrete example and ask again. If it is still not a choice, ask one smaller question that would settle it. If that is still not a choice, it goes to Open Questions. The agent never picks.

Use the host's question tool; prose only when none exists. Inside a subagent, return the next question to the parent. See [`references/host-tools.md`](references/host-tools.md).

### 5. Resolve unknowns

In order: the codebase, then authoritative sources (cite them), then the user, then Open Questions. Nothing is written as decided unless a file, a source, or the user settled it.

### 6. Show state; re-plan on divergence

After every answer, setup included, show the decision list (choice plus who or what settled it) and one short progress line: decisions done out of the estimate, open questions counted separately, and the current group's name (for example "3 of 8-11 done, 1 open - Where the checks live"). Before the map is approved, show setup steps instead (for example "Setup 1 of 3: depth done").

An answer diverges when it adds or removes a group, flips an earlier decision, or moves the estimate by 30% or more against the last approved map. Then show what changed in the map and get approval before the next question.

If an answer asks for new work instead of picking an option, show the map with the new work added and ask once whether to add it and use that map. If yes, ask the original question again.

### 7. Stop

Stop when every step is settled, or when the user says so. On an early stop, list every unasked question, mark which you think block a step (a step can't be written without it) with a reason for each, and have the user confirm or change that list. Ask each confirmed blocker. If declined, ask once more in simpler words with an example and one line on which step it blocks; a declined blocker goes to Open Questions marked blocking. Everything else goes to Open Questions. Never hint at an answer for any of them.

Ready when: every step names its files and verification, every decision traces to code, a source, or the user, nothing blocks the first step, and out-of-scope is written down. If 8-10 questions in it isn't converging, propose phases and plan phase 1.

### 8. Write the file

Always ask where to save the file, early stop included. Offer an existing plans folder if there is one, plus `docs/plans/<yyyy-mm-dd>-<slug>.md` and `~/plans/<yyyy-mm-dd>-<slug>.md` (outside the repo). Other paths come via Other. Write one file from the template. Print only the path, the Summary, and the open-question count, ask whether to implement, and stop.

## Plan Template

Short sentences. Tables one line per row. Reasoning goes in Details.

```markdown
# <Title>

## Summary
<!-- 3-5 lines: goal, tier, approach, size, main risk -->

## Scope
**In scope**
1. <item>

**Out of scope**
1. <item>

## Steps
1. **<step>** - <change>. Files: `...`. Verify: <how>.

## Details
<!-- Grounding with paths, research and sources, rejected options -->

## Done when
1. <observable condition>

## Decisions
| Decision | Choice | Settled by |
| - | - | - |
| <question> | <choice> | user / `path:line` / <url> |

## Verification
<!-- Tests and checks -->

## Open questions
| Item | Blocks | Who settles it |
| - | - | - |
```

## References

- [`references/question-bank.md`](references/question-bank.md) - what to ask per kind of change, and what to look up instead
- [`references/host-tools.md`](references/host-tools.md) - question tools per host and prose fallback
- [`references/common-mistakes.md`](references/common-mistakes.md) - mistakes and fixes
