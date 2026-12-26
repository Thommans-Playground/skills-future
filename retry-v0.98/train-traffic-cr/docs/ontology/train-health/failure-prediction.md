---
name: FailurePrediction
context: train-health
type: aggregate-root
status: approved
definition: "The estimated likelihood that one onboard system of a train fails before the train reaches the end of its route."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "is for", to: OnboardSystem, from_count: "0..*", to_count: "1" }
  - { verb: "looks ahead along", to: Route, from_count: "0..*", to_count: "1" }
attributes:
  - { name: train, type: "train number", required: true }
  - { name: system, type: "system id", required: true }
  - { name: likelihood, type: "0 to 1", required: true }
  - { name: until, type: "end of route", required: true }
  - { name: at, type: "time", required: true }
sources: [FR-019, FR-020]
open_questions:
  - "OPEN-011: from what data a failure is predicted"
---

# FailurePrediction

The estimated likelihood that one onboard system of a train fails before the train reaches the end of its route.

Rules: RULE-014.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Recomputed and compared with its threshold as one thing. | value-object: it is kept to compare with what happened | VBench only |
| Aggregate root | FailurePrediction | It is its own root: what must stay consistent is inside it. | | VBench only |

## Built as

Stored in table `th_failure_prediction` of the [train-health data](../../architecture/data/train-health.md); served by the [health-service API](../../architecture/api/health-service.md).
