---
id: RULE-012
name: A lost train is assumed anywhere it could be
context: collision-avoidance
status: approved
statement: "A lost train is treated as occupying every section it could have reached since its last fix, at its maximum speed."
applies_to: [ThreatenedCollision, TrackedTrain]
satisfies: [FR-012, NFR-003]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-015: the safety margin"
---

# RULE-012: A lost train is assumed anywhere it could be

Fail-safe: losing a position must never make a collision look less likely.

- OPEN-015: the safety margin
