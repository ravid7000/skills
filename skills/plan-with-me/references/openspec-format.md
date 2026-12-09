# OpenSpec change format

Taken from OpenSpec's default `spec-driven` schema: [`schemas/spec-driven/schema.yaml`](https://github.com/Fission-AI/OpenSpec/blob/main/schemas/spec-driven/schema.yaml) and its [templates](https://github.com/Fission-AI/OpenSpec/tree/main/schemas/spec-driven/templates). If the project's `openspec/` uses a different schema, or the `openspec` CLI disagrees with this page, follow the project and the CLI. With the CLI installed, `openspec instructions <artifact> --change <id>` prints the current rules.

## Layout

```text
openspec/
├── specs/<capability>/spec.md      # current truth; don't edit while planning
└── changes/<change-id>/
    ├── .openspec.yaml              # optional: schema, created, skip_specs
    ├── proposal.md
    ├── design.md
    ├── tasks.md
    └── specs/<capability>/spec.md  # deltas against openspec/specs
```

A change id is lowercase kebab-case, e.g. `add-csv-export`, `migrate-auth-to-oidc`.

## proposal.md - why and what

```markdown
# Proposal

## Why
<1-2 sentences: the problem, and why now.>

## What Changes
- <specific change>. Mark breaking changes with **BREAKING**.

## Capabilities

### New Capabilities
- `<capability>`: <what it covers>

### Modified Capabilities
- `<existing-capability>`: <which requirement changes>

## Impact
<Affected code, APIs, dependencies, systems.>
```

- Name a capability for a lasting behavior (`user-auth`), not this change's work (`add-login-endpoint`). Reuse an existing capability's exact path rather than inventing a near-duplicate.
- Every capability listed needs a delta spec. A change with no behavior change (pure refactor, tooling, docs) lists none and sets `skip_specs: true` in `.openspec.yaml`. Never invent a requirement to pass validation.
- Keep it to 1-2 pages. How goes in design.md.

## specs/\<capability>/spec.md - the behavior contract

```markdown
# Spec Delta

## Purpose
<New capabilities only: 1-2 sentences, 50+ characters. Omit for an existing capability.>

## ADDED Requirements

### Requirement: User can export data
The system SHALL let users export their data as CSV.

#### Scenario: Successful export
- **WHEN** the user clicks "Export"
- **THEN** the system downloads a CSV file with all their data

## MODIFIED Requirements
<The ENTIRE existing requirement block, copied from openspec/specs and edited. The header must match exactly.>

## REMOVED Requirements

### Requirement: Legacy export
**Reason**: Replaced by the new export
**Migration**: Use /api/v2/export

## RENAMED Requirements
- FROM: `### Requirement: Old name`
- TO: `### Requirement: New name`
```

- Include only the delta sections you need.
- Use SHALL or MUST, never should or may.
- Every requirement has at least one scenario. A scenario heading has exactly four `#`. Each scenario has a **WHEN** (or **GIVEN**) and a **THEN**.
- One behavior per requirement. Keep the text before the first scenario to 500 characters or fewer.
- Describe observable behavior: inputs, outputs, errors, constraints. No class names, library choices, or implementation steps.
- Use ADDED for new concerns. Use MODIFIED only when existing behavior changes, and include the whole block: partial content loses detail at archive.

## design.md - how

```markdown
# Design

## Context
<Current state and constraints, with sources. Point to proposal.md for the why.>

## Goals / Non-Goals
**Goals:** ...
**Non-Goals:** ...

## Decisions

| Decision | Choice | Decided by | Source / reason |
| - | - | - | - |
| <question> | <choice> | user / agent / agent (delegated) | <path:line, URL, or the user's answer> |

<Under the table, a short paragraph for each decision that needs it: alternatives considered and why they lost.>

## Risks / Trade-offs
- [Risk] → Mitigation

## Migration Plan
<Deploy and rollback steps, if any.>

## Open Questions
| Question | Blocks | Who settles it |
| - | - | - |
```

Open Questions are only for unknowns that can wait without changing the specs, the approach, or the tasks. Anything else gets asked now.

## tasks.md - the checklist

```markdown
# Tasks

## 1. <Group name>

- [ ] 1.1 <Change>. Verify: <test or check>
- [ ] 1.2 <Change>. Verify: <test or check>

## 2. <Group name>

- [ ] 2.1 ...
```

Keep the `- [ ] N.N` form exactly: OpenSpec tracks progress by parsing it. Order tasks so each can be verified on its own.

## Validate

```bash
openspec validate <change-id> --strict
```

Fix every error and warning. Without the CLI, check the rules above by hand.
