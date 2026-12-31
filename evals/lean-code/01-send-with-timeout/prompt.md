---
tags: [lean-code]
max_turns: 80
timeout_seconds: 1200
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

Add `send` to this API client, in `src/send.ts`, as a named export:

`send<T>(path: string, options?: { method?, body?, headers?, getToken?, timeoutMs?, signal? }): Promise<T>`

- `method` defaults to `GET`. The URL is `baseUrl` plus the path.
- When `body` is given, it is sent as JSON with `Content-Type: application/json`. Without a body, neither is sent.
- `headers` is a plain object and is sent along. If it has `Content-Type` or `Authorization`, the caller's value wins.
- `getToken` returns a string or a promise of one. It is sent as `Authorization: Bearer <token>`. Call it once per `send`.
- It resolves with the parsed JSON body, or with `undefined` for status 204.
- Any other response that isn't ok rejects with the existing `HttpError`.
- `timeoutMs` defaults to 10000. It covers one request including reading its body, not `getToken` and not the wait below. When it passes, abort the request and reject with a new `TimeoutError` in `src/errors.ts`, whose name is `TimeoutError` and whose message is for example `POST /orders timed out after 10000 ms`.
- On status 429 with a `Retry-After` header in whole seconds, wait that long and send the request once more. If that also fails, or if the header is missing or not a whole number, reject with the `HttpError`.
- `signal` is an `AbortSignal` that cancels at any point, including during the wait and while `getToken` runs. `send` then rejects right away with `signal.reason` and sends nothing more. If it is already aborted, nothing is sent and `getToken` is not called.

Nobody can answer questions while you work, and everything you need to decide is above.
