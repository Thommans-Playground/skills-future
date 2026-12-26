---
name: CollisionThreatened
context: collision-avoidance
type: domain-event
status: approved
definition: "A threatened collision has been detected."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: collision, type: "id", required: true }
  - { name: trains, type: "two train numbers", required: true }
sources: [FR-013]
open_questions: []
---

# CollisionThreatened

A threatened collision has been detected.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Monitoring alerts both regions' dispatchers. | — | VBench only |
