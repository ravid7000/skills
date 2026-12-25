---
tags: [skill-creator]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

Write a launch email, one version for engineers and one for managers. Goal: engineers start using one-click rollback, and managers know it exists so they can tell their teams.

What's launching: our internal deploy tool 'Shipit' now supports one-click rollback. Rollback takes under 2 minutes (measured last month across 40 rollbacks). It's live for all services from Monday 14 December. Engineers can find the docs at the 'Rollback' page in the Shipit wiki. Questions go to the #shipit channel.

Engineers: they deploy with Shipit every day and know it well. They care about how fast rollback is and how it works. They read it by email. Next step: read the 'Rollback' page in the Shipit wiki.

Managers: engineering managers who know Shipit exists but don't use it themselves. They care about shorter outages after a bad deploy. They read it by email. Next step: tell their teams about it.
