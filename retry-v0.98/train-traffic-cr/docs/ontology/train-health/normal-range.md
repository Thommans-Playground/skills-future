---
name: NormalRange
context: train-health
type: value-object
status: approved
definition: "The values an onboard system's readings should stay between."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: low, type: "number", required: true }
  - { name: high, type: "number", required: true }
sources: [FR-017]
open_questions:
  - "OPEN-011: who sets each normal range"
---

# NormalRange

The values an onboard system's readings should stay between.

Rules: RULE-013.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Defined by its values. | — | VBench only |

## Built as

Stored in table `th_normal_range` of the [train-health data](../../architecture/data/train-health.md); served by the [health-service API](../../architecture/api/health-service.md).
