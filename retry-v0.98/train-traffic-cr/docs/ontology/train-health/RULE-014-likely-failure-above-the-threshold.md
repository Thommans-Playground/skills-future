---
id: RULE-014
name: Likely failure above the threshold
context: train-health
status: approved
statement: "A failure prediction whose likelihood is above its kind's failure threshold raises an alert."
applies_to: [FailurePrediction, FailureThreshold]
satisfies: [FR-020]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-011: the thresholds"
---

# RULE-014: Likely failure above the threshold

Only likely failures reach the dispatcher.

- OPEN-011: the thresholds
