---
name: CollisionDetector
context: collision-avoidance
type: domain-service
status: approved
definition: "Checks each new position against the other trains near it and finds threatened collisions."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "finds", to: ThreatenedCollision, from_count: "1", to_count: "0..*", kind: dependency }
attributes: []
sources: [FR-012]
open_questions: []
---

# CollisionDetector

Checks each new position against the other trains near it and finds threatened collisions.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-service | The check reads two trains and their routes and belongs to neither. | — | VBench only |
