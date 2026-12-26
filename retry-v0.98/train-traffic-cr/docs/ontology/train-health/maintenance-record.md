---
name: MaintenanceRecord
context: train-health
type: aggregate-root
status: approved
definition: "A record of one maintenance job done on a train: the onboard system, the work, who did it and when."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "is of", to: OnboardSystem, from_count: "0..*", to_count: "1" }
  - { verb: "is for", to: Train, from_count: "0..*", to_count: "1" }
attributes:
  - { name: train, type: "train number", required: true }
  - { name: system, type: "system id", required: true }
  - { name: work, type: "text", required: true }
  - { name: by, type: "maintenance engineer", required: true }
  - { name: at, type: "time", required: true }
  - { name: corrects, type: "record id, optional", required: true }
sources: [FR-021, FR-022]
open_questions: []
life_out: [change, remove]
---

# MaintenanceRecord

A record of one maintenance job done on a train: the onboard system, the work, who did it and when.

Rules: RULE-015.

**Out of its life here:** change, remove, because a correction is a new record (RULE-015).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Each record stands on its own and is never changed (RULE-015). | entity under Train: the train would be saved with every maintenance job | VBench only |
| Aggregate root | MaintenanceRecord | It is its own root: what must stay consistent is inside it. | | VBench only |

## Built as

Stored in table `th_maintenance_record` of the [train-health data](../../architecture/data/train-health.md); served by the [health-service API](../../architecture/api/health-service.md).
