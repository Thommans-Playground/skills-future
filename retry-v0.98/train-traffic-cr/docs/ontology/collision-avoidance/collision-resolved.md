---
name: CollisionResolved
context: collision-avoidance
type: domain-event
status: approved
definition: "A threatened collision has ended."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: collision, type: "id", required: true }
sources: [FR-015]
open_questions: []
---

# CollisionResolved

A threatened collision has ended.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Monitoring clears the alerts. | — | VBench only |
