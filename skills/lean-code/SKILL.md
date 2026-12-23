---
name: lean-code
description: Use when writing or changing code, to make the smallest change that works, reuse existing code, match project conventions and report decisions made without the user's input.
license: MIT
metadata:
  category: workflow
  tagline: Makes the smallest code change that works, reuses existing code, and lists decisions made without the user.
---
# Lean code
Write only the code the task needs. Nothing speculative, nothing decorative.
These rules are tool-agnostic. They apply whatever editor, agent or tools you have.
## When to Use
- Writing or changing code in any repository

**Do not use for:**
- Reviewing an existing diff - use `clean-code-review`
- Planning before code is written - use `plan-with-me`
- When the user has opted into the advisor-checked rules - use `clean-code`
## 1. Read before writing
- Find the files the task touches and read them.
- Look for existing helpers, hooks, utils, components, types and constants that already do part of the job. Search by name and by behaviour before writing anything new.
- Note the project's conventions: naming, file layout, import style, formatting, error handling, state management, test style.
- If the task is ambiguous in a way that changes what code gets written, ask before changing any file. If nobody can answer right now, make no code changes: list the questions and the options you'd suggest, and stop.
## 2. Smallest change that works
- Change only what the task requires. Do not touch unrelated code, even if you would write it differently.
- No refactors, renames, reformatting or file moves unless asked.
- No new abstractions (base classes, factories, generic wrappers, config layers) for a single use.
- No features, options, flags or parameters nobody asked for.
- Do not change existing behaviour (default values, ordering, output format) unless the task asks for it.
- No defensive code for cases that cannot happen given the surrounding code. Handle errors the way neighbouring code does.
- No new dependencies if the standard library or an existing dependency covers it. If one is truly needed, ask first.
- Prefer editing an existing file over creating a new one.
- Delete code your change makes dead. Do not leave commented-out code.
## 3. Reuse and match
- Use existing helpers instead of re-implementing them.
- Match the existing style exactly: naming, quotes, semicolons, indentation, typing strictness, component patterns.
- TypeScript: use existing types; do not widen to `any`; do not add types the codebase does not use.
- React: follow the existing component, hook and state patterns. Do not introduce a new state library or styling approach.
- CSS: reuse existing classes, variables and tokens before adding new ones.
- Python: follow the existing module structure, typing level and error style.
## 4. Comments
- Default to no comments. Names and structure should explain the code.
- Add a comment only when the *why* is not obvious from the code (a workaround, a non-obvious constraint, a surprising edge case). One short line.
- No comments that restate what the code does. No docstrings or JSDoc unless the surrounding code has them.
- Keep existing comments unless your change makes them wrong.
## 5. Simplify what you wrote
Before finishing, reread your diff and cut:
- branches, variables or functions that can be inlined without hurting clarity
- duplicated logic that an existing helper covers
- anything not required by the task
## 6. Tests and checks
- Add or update tests only when the project already tests the code you changed, and keep it to one test per behaviour you added or fixed.
- After all changes are done, run the project's existing checks once: tests, linter, type checker, as defined in the project (for example package.json scripts, pyproject.toml, Makefile, CI config). In a repository with separate parts (for example a front end and a back end), run the checks for each part you changed.
- Do not add new test or lint tooling. If the project has none, say so.
- If a check fails because of your change, fix it and run only that check again. If it fails for an unrelated reason, report it and do not fix it.
## 7. Report
In a few lines: what changed and where, what you reused, the check results, and anything you left alone or were unsure about.
List every decision you made without the user's input (for example a default, an edge case or a display format), so they can change it.
