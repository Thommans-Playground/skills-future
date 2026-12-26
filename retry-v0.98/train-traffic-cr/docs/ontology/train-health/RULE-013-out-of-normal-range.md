---
id: RULE-013
name: Out of normal range
context: train-health
status: approved
statement: "An onboard reading outside its onboard system's normal range raises an alert."
applies_to: [OnboardReading, NormalRange]
satisfies: [FR-017]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-011: who sets the ranges"
---

# RULE-013: Out of normal range

Faults are told before they matter.

- OPEN-011: who sets the ranges
