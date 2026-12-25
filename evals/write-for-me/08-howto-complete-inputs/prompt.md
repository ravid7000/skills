---
tags: [skill-creator]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

Write a how-to guide so developers on my team can push their first branch to GitHub: create a new branch, commit a change on it, and push it.

Readers: developers on my team who use Git every day on their laptops but are new to GitHub. They care about not breaking the main branch. They'll read it on our internal docs wiki. Next step after the guide: open a pull request, which is covered on our wiki page 'Opening a pull request'.

Details: we're on Git 2.43. The repo is github.com/example-org/webapp and its default branch is main. Everyone has already cloned it and has write access. They sign in over HTTPS with Git Credential Manager, which is already set up. Branch names follow feature/<ticket>-<short-name>. They push straight to the team repo, not to a fork.
