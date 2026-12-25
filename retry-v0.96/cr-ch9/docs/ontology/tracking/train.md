---
name: Train
context: tracking
type: aggregate-root
status: approved
definition: "One train running in the network, known by its identity and consist, whose current position the system keeps."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "has", to: TrainPosition, from_count: "1", to_count: "0..1", kind: composition }
  - { verb: "is fitted with", to: OnboardComputer, from_count: "1", to_count: "1" }
attributes: 
  - { name: trainId, type: "id", required: true }
  - { name: consist, type: "list of vehicles", required: true }
  - { name: maxSpeed, type: "mph", required: true }
  - { name: brakingCurve, type: "braking distance by speed", required: true }
  - { name: regionId, type: "Region id", required: true }
  - { name: reporting, type: "state", required: true }
sources: [FR-012, FR-013, FR-014, FR-029]
open_questions: []
---

# Train

One train running in the network, known by its identity and consist, whose current position the system keeps.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Its position is updated alone, many times a second across the network. | entity under Region: trains cross regions | ETCS train position report (unverified); TAF TSI train running information (unverified) |
| Aggregate root | Train | Its latest position and reporting state change together. |  |  |

## Built as

Stored in table `trk_train` of the [tracking data](../../architecture/data/tracking.md); served by the [tracking operations](../../architecture/api/tracking.md), in the tracking hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/train-states.puml) and each use case's own state diagram draw from it, and name the same states. Before the use cases exist, each move cites the requirement that asks for it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Reporting` | positions arrive within the time budget and meet the accuracy | no |
| `Degraded` | positions arrive without GPS, below the accuracy; marked as such | no |
| `Silent` | no position within its staleness limit | no |
| `Gone` | left the network or handed to a neighbour | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | enter the network | system | a route is issued or a neighbour's train accepted | `Reporting` |  | UC-013 step 4 |
| `Reporting` | lose GPS | system | accuracy worse than 10 yards (RULE-005) | `Degraded` |  | UC-001 3a |
| `Degraded` | regain GPS | system | accuracy within 10 yards | `Reporting` |  | UC-001 3b |
| `Reporting` | no report within staleness limit | timer |  | `Silent` | TrainWentSilent sent | UC-001 *a |
| `Degraded` | no report within staleness limit | timer |  | `Silent` | TrainWentSilent sent | UC-001 *a |
| `Silent` | report arrives | system |  | `Reporting` |  | UC-001 *a |
| `Reporting` | pass the boundary point | system | handover accepted | `Gone` |  | UC-013 step 5 |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion, named once the use case is written.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Gone` | position report | ignores it and logs it; the train is the neighbour's | AC-013-09 |
