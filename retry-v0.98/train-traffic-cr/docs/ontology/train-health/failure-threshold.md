---
name: FailureThreshold
context: train-health
type: value-object
status: approved
definition: "The likelihood above which a predicted failure of a kind of onboard system is alerted."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: systemKind, type: "text", required: true }
  - { name: likelihood, type: "0 to 1", required: true }
sources: [FR-020]
open_questions: []
---

# FailureThreshold

The likelihood above which a predicted failure of a kind of onboard system is alerted.

Rules: RULE-014.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A setting defined by its values. | — | VBench only |

## Built as

Stored in table `th_failure_threshold` of the [train-health data](../../architecture/data/train-health.md); served by the [health-service API](../../architecture/api/health-service.md).
