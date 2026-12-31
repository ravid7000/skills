---
name: clean-code-review
description: Deprecated, replaced by `review-code`. Use when the user asks for clean-code-review by name; for any other review, load `review-code` directly.
license: MIT
metadata:
  category: workflow
  tagline: Deprecated. Use review-code instead.
---

# Clean Code Review (deprecated)

This skill is replaced by `review-code` and will be removed in the next major version.

## When to Use

- The user asks for `clean-code-review` by name. Tell them it is deprecated, then load `review-code` and follow it.

If `review-code` is not installed, tell the user and give them this command. Do not install it yourself:

```bash
npx skills add ravid7000/skills --skill review-code
```

**Do not use for:** anything else. Use `lean-code` to write code and `review-code` to review it.
