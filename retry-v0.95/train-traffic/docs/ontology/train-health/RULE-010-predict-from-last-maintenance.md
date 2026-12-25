---
id: RULE-010
name: Predictions start from the last maintenance
context: train-health
status: approved
statement: "A unit's failure prediction uses only its readings since its last maintenance record."
applies_to: [FailurePrediction, MonitoredUnit]
satisfies: [FR-034]
enforced_in: []
proved_by: []
open_questions: ["OPEN-014: how accurate a prediction must be"]
---

# RULE-010: Predictions start from the last maintenance

A unit's failure prediction uses only its readings since its last maintenance record. It serves FR-034; without it, a unit just replaced would still look worn, and a worn one could look new.
