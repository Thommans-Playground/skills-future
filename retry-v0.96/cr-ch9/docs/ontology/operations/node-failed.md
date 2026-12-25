---
name: NodeFailed
context: operations
type: domain-event
status: approved
definition: "A node stopped answering."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: nodeId, type: "id", required: true }
  - { name: at, type: "date-time", required: true }
sources: [FR-041]
open_questions: []
---

# NodeFailed

A node stopped answering.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | The partner and the operator's display react. | a call | common practice |
