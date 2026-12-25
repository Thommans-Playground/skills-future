---
name: FailureRiskRaised
context: train-health
type: domain-event
status: approved
definition: "A unit's likelihood of failing before the journey ends passed the threshold."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: unitId, type: "id", required: true }
  - { name: trainId, type: "id", required: true }
  - { name: likelihood, type: "0 to 1", required: true }
  - { name: depot, type: "place", required: true }
sources: [FR-035]
open_questions: []
---

# FailureRiskRaised

A unit's likelihood of failing before the journey ends passed the threshold.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Dispatchers and maintenance crews react. | a call | common practice |
