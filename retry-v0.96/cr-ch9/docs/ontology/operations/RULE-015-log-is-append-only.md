---
id: RULE-015
name: The log is never changed
context: operations
status: approved
statement: "No log entry is changed or removed once written."
applies_to: [LogEntry]
satisfies: [FR-030, FR-044, NFR-018]
enforced_in: []
proved_by: []
open_questions: ["OPEN-015: how long entries are kept"]
---

# RULE-015: The log is never changed

No log entry is changed or removed once written. It serves FR-030, FR-044, NFR-018; without it, what happened before an incident could be rewritten.
