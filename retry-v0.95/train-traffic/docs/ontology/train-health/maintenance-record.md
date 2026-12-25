---
name: MaintenanceRecord
context: train-health
type: aggregate-root
status: approved
definition: "An entry saying what maintenance was done on a unit of a train: the work, the parts replaced, who and when; never changed, only corrected by a later record."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "corrects", to: MaintenanceRecord, from_count: "0..1", to_count: "0..1" }
attributes: 
  - { name: recordId, type: "id", required: true }
  - { name: trainId, type: "Train id", required: true }
  - { name: unitId, type: "unit id", required: true }
  - { name: work, type: "text", required: true }
  - { name: partsReplaced, type: "list", required: true }
  - { name: by, type: "crew member", required: true }
  - { name: at, type: "date-time", required: true }
  - { name: corrects, type: "record id, optional", required: true }
  - { name: status, type: "state", required: true }
sources: [FR-036, FR-037, FR-038]
open_questions: 
  - "OPEN-015: how long records are kept"
life_out: [remove]
---

# MaintenanceRecord

An entry saying what maintenance was done on a unit of a train: the work, the parts replaced, who and when; never changed, only corrected by a later record.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Written by people on their own schedule, read by prediction by ID. | entity under MonitoredUnit: records outlive a unit moved between trains | ISO 13374 / MIMOSA maintenance events (unverified) |
| Aggregate root | MaintenanceRecord | Each record is saved alone and never changed (RULE-009). |  |  |

## Built as

Stored in table `hlt_maintenance_record` of the [train-health data](../../architecture/data/train-health.md); served by the [train-health operations](../../architecture/api/train-health.md), in the train-health hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/maintenance-record-states.puml) and each use case's own state diagram draw from it, and name the same states. Before the use cases exist, each move cites the requirement that asks for it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Recorded` | the current word on that work | no |
| `Corrected` | a later record corrects it; kept as it was | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | record | Maintenance crew |  | `Recorded` | MaintenanceRecorded sent | UC-012 step 4 |
| `Recorded` | corrected by a new record | Maintenance crew | the correction names it (RULE-009) | `Corrected` |  | UC-012 3a |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion, named once the use case is written.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Recorded` | edit or delete | refuses: "Maintenance records cannot be changed; add a correction" | AC-012-06 |

Out of its life on purpose (assumed, in the usecase step): removing a record (`remove`), by RULE-009; how long records are kept is OPEN-015.
