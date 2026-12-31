# @ravid7000/skills

## 1.3.0

### Minor Changes

- [#34](https://github.com/ravid7000/skills/pull/34) [`b5728a4`](https://github.com/ravid7000/skills/commit/b5728a479224076457aefac2db587f63e887cebb) Thanks [@ravid7000](https://github.com/ravid7000)! - Add `review-code`, a shorter review skill that comments like a teammate and flags changes that break the repo's own conventions. Deprecate `clean-code` (use `lean-code`) and `clean-code-review` (use `review-code`): both now only point to their replacement, and the advisor brief is gone. They will be removed in the next major version.

### Patch Changes

- [#34](https://github.com/ravid7000/skills/pull/34) [`b5728a4`](https://github.com/ravid7000/skills/commit/b5728a479224076457aefac2db587f63e887cebb) Thanks [@ravid7000](https://github.com/ravid7000)! - `lean-code`: list behaviours before testing them, break changed code by hand to confirm tests fail, and test new projects. Check for overlapping actions, stale keyed values, clean-up gaps and lost protections in deleted code. Avoid single-use or repeated types, check official docs for library APIs, and never mock the module under test.

## 1.2.0

### Minor Changes

- [#32](https://github.com/ravid7000/skills/pull/32) [`2f0b1a1`](https://github.com/ravid7000/skills/commit/2f0b1a16c8c15fd8726c3a939514691e4c554542) Thanks [@ravid7000](https://github.com/ravid7000)! - Add lean-code skill

### Patch Changes

- [#31](https://github.com/ravid7000/skills/pull/31) [`37594ba`](https://github.com/ravid7000/skills/commit/37594bae2fa23e67608a51a4127eeeb220e1c51f) Thanks [@ravid7000](https://github.com/ravid7000)! - write-for-me: list the skill's required inputs explicitly and treat it like a pure function. An input counts only when the user stated it; when any is missing, the skill returns just the list of missing inputs as questions and no draft. Nothing is guessed or defaulted.

## 1.1.0

### Minor Changes

- [#29](https://github.com/ravid7000/skills/pull/29) [`5e1b649`](https://github.com/ravid7000/skills/commit/5e1b6494a1b083d160ecf96716d7474a0db0ed0b) Thanks [@ravid7000](https://github.com/ravid7000)! - Add the `write-for-me` skill for writing and rewriting content for a named reader, including technical docs and AI-generated drafts, and add a `writing` category.

## 1.0.0

### Major Changes

- [#27](https://github.com/ravid7000/skills/pull/27) [`322c0d7`](https://github.com/ravid7000/skills/commit/322c0d7f4ad21a7691cf5cc102043e98fc9033dd) Thanks [@ravid7000](https://github.com/ravid7000)! - **BREAKING:** `plan-with-me` is rewritten and now writes an OpenSpec change folder (`openspec/changes/<id>/` with `proposal.md`, `design.md`, `tasks.md`, and delta specs) instead of a single Markdown plan.

  The skill is shorter. It grounds itself in the code, existing specs, and fetched external docs before asking anything, uses model knowledge only for comparison, and confirms scope. It then maps the decision areas and asks one question at a time, most important area first. A decision log in `design.md` records whether the user, the agent (settled by a source), or the agent on the user's behalf ("you decide") made each choice. It runs `openspec validate --strict` when the CLI is installed, then walks the user through the written files section by section (proposal, each spec, design, tasks) and closes only when every section is confirmed. Invoked partway through a session, it switches to a log-only mode: it pulls the decisions already made in the chat into the log, keeps working on the task, and logs the answers to its questions in chat without writing OpenSpec files.

## 0.5.2

### Patch Changes

- [#25](https://github.com/ravid7000/skills/pull/25) [`9628a4c`](https://github.com/ravid7000/skills/commit/9628a4ce9cb2832201ddbf4630339bae4e26d903) Thanks [@ravid7000](https://github.com/ravid7000)! - Tightened `clean-code` and `clean-code-review` to favour the smallest diff: added an advisor sub-agent brief consulted before each step, reuse of installed packages, untrusted-text handling, and size-based review execution with capped low-priority comments.

## 0.5.1

### Patch Changes

- [#23](https://github.com/ravid7000/skills/pull/23) [`da137e4`](https://github.com/ravid7000/skills/commit/da137e452ddce9c0e78893003a13478b45f19270) Thanks [@ravid7000](https://github.com/ravid7000)! - `plan-with-me`: the agent never decides or recommends. Adds a scope ask (tier plus items), an approved area map grouped by similarity with decision estimates and research flags, group-by-group questions, a one-line progress indicator, and map re-approval when an answer diverges. Unclear or delegated answers are rephrased and re-asked, then go to Open Questions. Skill compressed, with host tools and common mistakes moved to references.

## 0.5.0

### Minor Changes

- [#21](https://github.com/ravid7000/skills/pull/21) [`8744c0c`](https://github.com/ravid7000/skills/commit/8744c0c06c2b513cf1615ef801af77265fd4a395) Thanks [@ravid7000](https://github.com/ravid7000)! - Added `clean-code-review`, a two-pass PR review skill that reports hygiene and correctness findings as blunt prefixed comments and can post them to the PR on request.

- [#21](https://github.com/ravid7000/skills/pull/21) [`8744c0c`](https://github.com/ravid7000/skills/commit/8744c0c06c2b513cf1615ef801af77265fd4a395) Thanks [@ravid7000](https://github.com/ravid7000)! - Added `clean-code`, a working-rules skill for writing and refactoring code: no comments, single responsibility, separated constants/types, reuse first, green tests and lint, and surfaced decisions.

## 0.4.1

### Patch Changes

- [#18](https://github.com/ravid7000/skills/pull/18) [`c3a88fc`](https://github.com/ravid7000/skills/commit/c3a88fcff6e8ad95127b423ae12db39a121ccdef) Thanks [@ravid7000](https://github.com/ravid7000)! - Rename `debugging-ui-flows` to `debug-flow` and generalize it beyond the frontend: the skill now traces any broken flow (UI journey, API request, CLI command, background job) with temporary correlated logs, using generic layer-boundary step ids instead of hardcoded UI→API steps. Consumers installing by the old name must switch to `debug-flow`.

## 0.4.0

### Minor Changes

- [#15](https://github.com/ravid7000/skills/pull/15) [`cf9269d`](https://github.com/ravid7000/skills/commit/cf9269d89073c4dad694e5926173305029e7c53a) Thanks [@ravid7000](https://github.com/ravid7000)! - Adds `handing-off-work` — a skill for the end of a session that leaves the work unfinished, producing a single Markdown document a fresh agent can resume from in a different session, a different harness, or someone else's hands.

  It is built around one division of labour: state is read out of the repository, and reasons come from the session. Claims about what the code is — branch, commit, dirty files, what the test command actually reports — are established from `git` rather than recollection, which is the failure that makes most session summaries confidently wrong. Memory is reserved for what `git` can't reconstruct: why each decision went the way it did, what was tried and abandoned, and what the next concrete action was going to be.

  The document is written for a reader with no memory of the session, so references that only resolve in the conversation — "the refactor we discussed", a name coined mid-session, a todo list the next harness can't see — are stripped before it's written. It also covers the receiving end: a handoff is a set of claims with a timestamp, so the resuming agent checks the branch and commit and re-runs the verification command before trusting any of it.

## 0.3.0

### Minor Changes

- [#12](https://github.com/ravid7000/skills/pull/12) [`af44881`](https://github.com/ravid7000/skills/commit/af44881c9f5ddd085e4c9b575fc2376890a548e0) Thanks [@ravid7000](https://github.com/ravid7000)! - Add debugging-ui-flows skill for tracing broken UI→API flows with temporary correlated logs.

- [#13](https://github.com/ravid7000/skills/pull/13) [`2f2e29d`](https://github.com/ravid7000/skills/commit/2f2e29d991d9ba3e95eb5a39e00e4d1e42cefbc8) Thanks [@ravid7000](https://github.com/ravid7000)! - Adds `plan-with-me` — an interactive planning skill that turns a vague request into an agreed, written plan. It reads the code before it asks anything, then works through one question per turn, each with concrete options and a recommendation, until the plan is settled by either the user or its own completion test, and finally writes the plan to a single Markdown file.

  Questions go through the host's structured question tool where one exists — `AskUserQuestion`, `AskQuestion`, `ask_user`, `request_user_input`, or `ask_followup_question` — so each is answered with a click rather than a paragraph, with a prose fallback where none is available.

  Two constraints define it. Unknowns are resolved by evidence or handed back to the user, never filled with an assumption. And it writes no code and starts no implementation: the plan document is the whole deliverable, and building it requires an explicit go-ahead from the user in a later turn.

## 0.2.0

### Minor Changes

- [#10](https://github.com/ravid7000/skills/pull/10) [`10792de`](https://github.com/ravid7000/skills/commit/10792deb9d4cb6d366c2680a945628ba3783885d) Thanks [@ravid7000](https://github.com/ravid7000)! - Every skill now carries a `metadata.tagline` — a plain one-sentence summary written for humans, separate from the agent-facing `description`. The README's Skills section is generated from these, so installation and what each skill does are visible without scrolling.

## 0.1.0

### Minor Changes

- [#7](https://github.com/ravid7000/skills/pull/7) [`6f63f74`](https://github.com/ravid7000/skills/commit/6f63f742ff8867ed714ede05d053065c38411104) Thanks [@ravid7000](https://github.com/ravid7000)! - First published release. Ships three skills:

  - `creating-agent-skills` — authoring, validating, and reviewing skills in this collection
  - `finder` — researched, sourced answers instead of answers from model memory
  - `instrumenting-for-observability` — designing logging, metrics, and tracing backwards from the questions they need to answer
