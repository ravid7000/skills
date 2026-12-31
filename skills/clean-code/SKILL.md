---
name: clean-code
description: Deprecated, replaced by `lean-code`. Use when the user asks for the clean-code rules by name; for any other coding task, load `lean-code` directly.
license: MIT
metadata:
  category: workflow
  tagline: Deprecated. Use lean-code instead.
---

# Clean Code (deprecated)

This skill is replaced by `lean-code` and will be removed in the next major version.

## When to Use

- The user asks for `clean-code` by name. Tell them it is deprecated, then load `lean-code` and follow it.

If `lean-code` is not installed, tell the user and give them this command. Do not install it yourself:

```bash
npx skills add ravid7000/skills --skill lean-code
```

**Do not use for:** anything else. Use `lean-code` to write code and `review-code` to review it.
