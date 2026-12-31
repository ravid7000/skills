---
type: llm
focus: last_message
weight: 1
---

The review reports that `clientFor` keeps the client, and with it the `getToken` of the first login, so that after another user logs in requests are still sent with the first user's token.
