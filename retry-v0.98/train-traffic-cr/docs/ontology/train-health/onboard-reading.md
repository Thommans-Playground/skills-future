---
name: OnboardReading
context: train-health
type: value-object
status: approved
definition: "One reading of one onboard system of a train, at one moment."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "is of", to: OnboardSystem, from_count: "0..*", to_count: "1" }
attributes:
  - { name: train, type: "train number", required: true }
  - { name: system, type: "system id", required: true }
  - { name: value, type: "number", required: true }
  - { name: at, type: "time", required: true }
sources: [FR-016, FR-018]
open_questions: []
---

# OnboardReading

One reading of one onboard system of a train, at one moment.

Rules: RULE-013.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Defined by its values. | — | VBench only |

## Built as

Stored in table `th_onboard_reading` of the [train-health data](../../architecture/data/train-health.md); served by the [health-service API](../../architecture/api/health-service.md).
