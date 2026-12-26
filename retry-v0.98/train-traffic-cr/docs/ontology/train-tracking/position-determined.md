---
name: PositionDetermined
context: train-tracking
type: domain-event
status: approved
definition: "A new position fix has been determined for a train."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: train, type: "train number", required: true }
  - { name: fix, type: "PositionFix", required: true }
sources: [FR-007]
open_questions: []
---

# PositionDetermined

A new position fix has been determined for a train.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Monitoring and collision avoidance act on each fix. | — | VBench only |
