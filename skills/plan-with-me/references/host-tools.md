# Host question tools

Check your own tool list first; it is the only authoritative source. Known names at the time of writing:

| Host | Tool | Notes |
| --- | --- | --- |
| Claude Code | `AskUserQuestion` | 1-4 questions per call, 2-4 options each, `header` ≤12 chars, `multiSelect` supported. "Other" is appended automatically. Unavailable inside `Task` subagents |
| Cursor | `AskQuestion` | Always available in Plan mode; in Agent mode it depends on the model |
| Gemini CLI | `ask_user` | 1-4 questions, `type` of `choice`, `text`, or `yesno`, `header` ≤16 chars |
| Codex CLI | `request_user_input` | Experimental - needs `collaboration_modes = true`, plan-mode only |
| Cline / Roo Code | `ask_followup_question` | One `question` plus a short list of suggested answers |

## Mapping a question onto a call

- **Context** and **consequence** go in the message right before the call. Keep the question text standalone; some hosts show only the picker.
- **Options** become the choices. Each `description` carries the tradeoff, not a restated label.
- No recommendation. Never mark an option "(Recommended)" or order options by preference.
- One question per call, even when the schema allows four.
- Never hand-write "Other" on a host that adds one. The free-text escape is how the user says "neither" or "I don't know".

## Prose fallback

Only on hosts with no question tool. Never fake a picker with numbered lists the host can't render. End the turn after asking.

```markdown
**<The question>**

Context: <what in the code raised this>

- **A - <option>** - <tradeoff, in terms of this codebase>
- **B - <option>** - <tradeoff>

This changes <which part of the plan>.
```
