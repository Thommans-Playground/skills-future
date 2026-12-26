---
id: RULE-011
name: Automatic braking stands
context: collision-avoidance
status: approved
statement: "A brake command sent for a threatened collision is not cancelled by anyone until the collision is resolved."
applies_to: [BrakeCommand, ThreatenedCollision]
satisfies: [FR-014, NFR-003]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-004: which wins when the automatic braking and a person disagree"
---

# RULE-011: Automatic braking stands

Assumed: a safety action must not be undone by a mistaken input.

- OPEN-004: which wins when the automatic braking and a person disagree
