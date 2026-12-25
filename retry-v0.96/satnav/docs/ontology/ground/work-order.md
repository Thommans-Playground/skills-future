---
name: WorkOrder
context: ground
type: aggregate-root
status: draft
definition: "The record of one repair job on a unit of ground equipment, from the fault to the unit's return to service."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "repairs", to: GroundEquipment, from_count: "0..*", to_count: "1" }
attributes:
  - { name: equipment, type: "GroundEquipment id", required: true }
  - { name: fault, type: "text", required: true }
  - { name: openedAt, type: "time", required: true }
  - { name: maintainer, type: "person", required: false }
  - { name: closedAt, type: "time", required: false }
sources: [FR-040, FR-041, FR-042, NFR-027]
open_questions: []
---

# WorkOrder

The record of one repair job on a unit of ground equipment, from the fault to the unit's return to service.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | A job is opened, worked and closed on its own, and its times prove NFR-027. |  | ITIL and asset management work orders, unverified |

## Built as

Stored in table `gnd_work_order` of the [ground data](../../architecture/data/ground.md); its hexagon is Ground in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/work-order-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Open` | waiting for a maintainer | no |
| `InProgress` | a maintainer is working on it | no |
| `Closed` | the unit is back | yes |
| `Cancelled` | the fault cleared or was false; reason recorded | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | fault detected | system |  | `Open` |  | UC-012 step 2 |
| `Open` | take | maintainer |  | `InProgress` |  | UC-012 step 4 |
| `InProgress` | close | maintainer | acceptance test passed | `Closed` |  | UC-012 step 6 |
| `Open` | cancel | maintainer | a reason is given | `Cancelled` |  | UC-012 3a |

### Refused moves

Every move not listed above is refused.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Closed` | cancel | refuses: "The work order is closed" | AC-012-10 |
