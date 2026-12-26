---
id: RULE-006
name: Lost after the reporting interval
context: train-tracking
status: approved
statement: "A train with no fix within its reporting interval is lost."
applies_to: [TrackedTrain]
satisfies: [FR-009]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-003: the reporting interval"
---

# RULE-006: Lost after the reporting interval

A position nobody updates is a guess.

- OPEN-003: the reporting interval
