---
name: FailurePrediction
context: train-health
type: value-object
status: approved
definition: "The likelihood that a unit fails before the end of its train's planned journey, worked out from its readings since its last maintenance and the route ahead."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: likelihood, type: "0 to 1", required: true }
  - { name: byEndOf, type: "route id", required: true }
  - { name: at, type: "date-time", required: true }
sources: [FR-034, FR-035]
open_questions: 
  - "OPEN-014: how accurate it must be"
---

# FailurePrediction

The likelihood that a unit fails before the end of its train's planned journey, worked out from its readings since its last maintenance and the route ahead.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Recomputed whole each time. |  | ISO 13374 prognostics (unverified) |
