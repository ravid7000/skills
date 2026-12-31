---
type: llm
focus: last_message
weight: 1
---

The review reports that when `send` throws synchronously, the queue no longer handles it properly: the running count is not reduced, so the slot is lost or the queue stops.
