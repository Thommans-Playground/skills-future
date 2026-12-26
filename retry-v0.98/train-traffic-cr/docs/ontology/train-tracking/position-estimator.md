---
name: PositionEstimator
context: train-tracking
type: domain-service
status: approved
definition: "Combines sensor readings into a position fix for a train."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "produces", to: PositionFix, from_count: "1", to_count: "0..*", kind: dependency }
attributes: []
sources: [FR-007, FR-008]
open_questions: []
---

# PositionEstimator

Combines sensor readings into a position fix for a train.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-service | Combining readings from several sources is work, not a thing. | — | VBench only |
