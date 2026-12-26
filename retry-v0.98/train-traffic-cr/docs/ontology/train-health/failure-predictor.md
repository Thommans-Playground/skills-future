---
name: FailurePredictor
context: train-health
type: domain-service
status: approved
definition: "Estimates failure likelihoods from readings, maintenance history and the route ahead."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "produces", to: FailurePrediction, from_count: "1", to_count: "0..*", kind: dependency }
attributes: []
sources: [FR-019]
open_questions: []
---

# FailurePredictor

Estimates failure likelihoods from readings, maintenance history and the route ahead.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-service | It reads several aggregates. | — | VBench only |
