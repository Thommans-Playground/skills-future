---
id: RULE-005
name: Degraded without GPS
context: train-tracking
status: approved
statement: "A tracked train whose latest fix used no GPS reading is degraded, and is tracked again on its next fix that does."
applies_to: [TrackedTrain, PositionFix]
satisfies: [FR-007, FR-008]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-002: what locates a train without GPS"
---

# RULE-005: Degraded without GPS

Dispatchers should know when positions rest on fewer sources.

- OPEN-002: what locates a train without GPS
