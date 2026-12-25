---
name: MonitoredUnit
context: train-health
type: aggregate-root
status: approved
definition: "One piece of onboard equipment on a train whose sensors are read, such as a brake unit or a bearing, with its health and failure prediction."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "is fitted to", to: Train, from_count: "1..*", to_count: "1" }
  - { verb: "has", to: SensorReading, from_count: "1", to_count: "0..*", kind: composition }
  - { verb: "has", to: FailurePrediction, from_count: "1", to_count: "0..1", kind: composition }
  - { verb: "is serviced by", to: MaintenanceRecord, from_count: "1", to_count: "0..*" }
attributes: 
  - { name: unitId, type: "id", required: true }
  - { name: trainId, type: "Train id", required: true }
  - { name: kind, type: "text", required: true }
  - { name: safeRange, type: "range per sensor", required: true }
  - { name: readRate, type: "per second", required: true }
  - { name: status, type: "state", required: true }
sources: [FR-031, FR-032, FR-033, FR-034, FR-035]
open_questions: 
  - "OPEN-013: which units are monitored"
  - "OPEN-014: the prediction threshold"
life_out: [remove]
---

# MonitoredUnit

One piece of onboard equipment on a train whose sensors are read, such as a brake unit or a bearing, with its health and failure prediction.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Its readings, alarms and prediction belong together, apart from the train's position. | entity under Train: health and position change at different rates in different contexts | ISO 13374 / MIMOSA OSA-CBM condition monitoring (unverified) |
| Aggregate root | MonitoredUnit | Its status follows its latest readings and prediction in one save. |  |  |

## Built as

Stored in table `hlt_monitored_unit` of the [train-health data](../../architecture/data/train-health.md); served by the [train-health operations](../../architecture/api/train-health.md), in the train-health hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/monitored-unit-states.puml) and each use case's own state diagram draw from it, and name the same states. Before the use cases exist, each move cites the requirement that asks for it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Normal` | readings in range and failure unlikely before the journey ends | no |
| `AtRisk` | failure likely before the journey ends | no |
| `Alarm` | a reading is out of its safe range | no |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | fit | Maintenance crew |  | `Normal` |  | UC-012 3d |
| `Normal` | reading out of range | system |  | `Alarm` | UnitAlarmRaised sent | UC-011 3a |
| `AtRisk` | reading out of range | system |  | `Alarm` | UnitAlarmRaised sent | UC-011 3a |
| `Alarm` | readings back in range | system |  | `Normal` |  | UC-011 3a |
| `Normal` | predict failure likely | system | likelihood over threshold (RULE-010) | `AtRisk` | FailureRiskRaised sent | UC-011 step 5 |
| `AtRisk` | maintained | Maintenance crew |  | `Normal` | prediction restarts (RULE-010) | UC-012 step 4 |

Out of its life on purpose (assumed, in the usecase step): removing a unit from the system (`remove`). A unit moved to another train is fitted there again (UC-012 3d); which units are monitored is OPEN-013.
