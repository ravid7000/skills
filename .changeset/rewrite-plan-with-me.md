---
"@ravid7000/skills": major
---

**BREAKING:** `plan-with-me` is rewritten and now writes an OpenSpec change folder (`openspec/changes/<id>/` with `proposal.md`, `design.md`, `tasks.md`, and delta specs) instead of a single Markdown plan.

The skill is shorter. It grounds itself in the code, existing specs, and fetched external docs before asking anything, uses model knowledge only for comparison, and confirms scope. It then maps the decision areas and asks one question at a time, most important area first. A decision log in `design.md` records whether the user, the agent (settled by a source), or the agent on the user's behalf ("you decide") made each choice. It runs `openspec validate --strict` when the CLI is installed, then walks the user through the written files section by section (proposal, each spec, design, tasks) and closes only when every section is confirmed. Invoked partway through a session, it switches to a log-only mode: it pulls the decisions already made in the chat into the log, keeps working on the task, and logs the answers to its questions in chat without writing OpenSpec files.
