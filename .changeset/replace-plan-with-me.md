---
"@ravid7000/skills": major
---

**BREAKING:** Removes `plan-with-me`. Install `plan-my-work` instead (`npx skills add ravid7000/skills --skill plan-my-work`).

Adds `plan-my-work`, a shorter planning skill. It grounds itself in the code, existing specs, and fetched external docs before asking anything, uses model knowledge only for comparison, and confirms scope. It then maps the decision areas and asks one question at a time, most important area first. A decision log records whether the user, the agent (settled by a source), or the agent on the user's behalf made each choice. The output is an OpenSpec change folder (`proposal.md`, `design.md`, `tasks.md`, delta specs), validated with `openspec validate --strict` when the CLI is installed.
