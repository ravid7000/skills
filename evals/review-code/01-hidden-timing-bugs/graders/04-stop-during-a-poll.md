---
type: llm
focus: last_message
weight: 1
---

The review reports that when the function returned by `watchStock` is called while a request is running, polling goes on afterwards, because the next timer is still set (or `onStock` is still called).
