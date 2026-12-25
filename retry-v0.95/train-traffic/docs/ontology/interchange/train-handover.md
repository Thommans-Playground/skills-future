---
name: TrainHandover
context: interchange
type: aggregate-root
status: approved
definition: "The passing of one train between this network and a neighbouring operator's at a boundary point, from the offer until the train crosses."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "hands over", to: Train, from_count: "0..*", to_count: "1" }
  - { verb: "is agreed with", to: NeighbourTrafficSystem, from_count: "0..*", to_count: "1" }
attributes: 
  - { name: handoverId, type: "id", required: true }
  - { name: trainId, type: "Train id", required: true }
  - { name: direction, type: "outgoing or incoming", required: true }
  - { name: boundaryPoint, type: "place", required: true }
  - { name: expectedAt, type: "date-time", required: true }
  - { name: status, type: "state", required: true }
  - { name: refusalReason, type: "text, optional", required: true }
sources: [FR-019, FR-020, FR-021]
open_questions: 
  - "OPEN-008: which neighbours and what they exchange"
---

# TrainHandover

The passing of one train between this network and a neighbouring operator's at a boundary point, from the offer until the train crosses.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Offered, accepted or refused and completed on its own, with a neighbour. | part of TrainRoute: it also exists for an incoming train with no route yet | TAF/TAP TSI train running and path messages (unverified) |
| Aggregate root | TrainHandover | Its status and the neighbour's answers change together. |  |  |

## Built as

Stored in table `ixg_train_handover` of the [interchange data](../../architecture/data/interchange.md); served by the [interchange operations](../../architecture/api/interchange.md), in the interchange hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/train-handover-states.puml) and each use case's own state diagram draw from it, and name the same states. Before the use cases exist, each move cites the requirement that asks for it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Offered` | offered to the receiving side, awaiting its answer | no |
| `Accepted` | the receiving side accepted | no |
| `Refused` | the receiving side refused, with a reason | yes |
| `Completed` | the train passed the boundary point; responsibility moved | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | offer | system or neighbour | the train is due at the boundary | `Offered` |  | UC-013 step 2, 1a |
| `Offered` | accept | Dispatcher or neighbour |  | `Accepted` |  | UC-013 step 4 |
| `Offered` | refuse | Dispatcher or neighbour | a reason is given | `Refused` |  | UC-013 3a |
| `Accepted` | pass boundary point | system |  | `Completed` | responsibility moves (RULE-013) | UC-013 step 5 |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion, named once the use case is written.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Refused` | pass boundary point | refuses the train's entry: the dispatcher is warned and protection treats it as a conflict | AC-013-07 |
