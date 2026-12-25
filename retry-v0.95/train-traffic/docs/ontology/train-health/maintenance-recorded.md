---
name: MaintenanceRecorded
context: train-health
type: domain-event
status: approved
definition: "Maintenance on a unit was recorded."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: recordId, type: "id", required: true }
  - { name: unitId, type: "id", required: true }
sources: [FR-036]
open_questions: []
---

# MaintenanceRecorded

Maintenance on a unit was recorded.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Prediction restarts from it. | a call | common practice |
