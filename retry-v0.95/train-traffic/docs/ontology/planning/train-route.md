---
name: TrainRoute
context: planning
type: aggregate-root
status: approved
definition: "The ordered track sections one train is to run over, from its origin to its destination or the region's boundary, with a planned time at each."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "is drawn for", to: Train, from_count: "0..*", to_count: "1" }
  - { verb: "follows", to: PlannedService, from_count: "0..*", to_count: "0..1" }
  - { verb: "is made of", to: RouteSection, from_count: "1", to_count: "1..*", kind: composition }
attributes: 
  - { name: routeId, type: "id", required: true }
  - { name: trainId, type: "Train id", required: true }
  - { name: serviceId, type: "planned service id, optional", required: true }
  - { name: sections, type: "list of RouteSection", required: true }
  - { name: status, type: "state", required: true }
  - { name: version, type: "number", required: true }
sources: [FR-006, FR-007, FR-008, FR-009, FR-010, FR-011]
open_questions: 
  - "OPEN-011: how many sections a route may hold"
---

# TrainRoute

The ordered track sections one train is to run over, from its origin to its destination or the region's boundary, with a planned time at each.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | A route is checked, issued, acknowledged, changed and cancelled on its own, while many routes share the network. | entity under TrafficPlan: routes exist without a plan, and live after it is withdrawn | ETCS movement authority (unverified); TAP TSI train path (unverified) |
| Aggregate root | TrainRoute | Its sections and their set state change together. |  |  |

## Built as

Stored in table `pln_train_route` of the [planning data](../../architecture/data/planning.md); served by the [planning operations](../../architecture/api/planning.md), in the planning hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/train-route-states.puml) and each use case's own state diagram draw from it, and name the same states. Before the use cases exist, each move cites the requirement that asks for it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Proposed` | drawn up, not yet checked | no |
| `Issued` | checked and sent onboard, awaiting the engineer's acknowledgement | no |
| `Active` | acknowledged; the train runs on it | no |
| `Completed` | the train reached its last section | yes |
| `Cancelled` | cancelled before the train started it | yes |
| `Replaced` | superseded by a changed route the engineer acknowledged | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | draw up | Dispatcher | the dispatcher controls the region (RULE-004) | `Proposed` |  | UC-004 step 1 |
| `Proposed` | submit | Dispatcher | feasible and unclaimed (RULE-002) | `Issued` | RouteIssued sent; sent onboard | UC-004 step 5 |
| `Issued` | acknowledge | Train engineer |  | `Active` | interlocking asked to set the first sections | UC-004 step 7 |
| `Active` | change | Dispatcher | the new route is feasible (RULE-002) and acknowledged (RULE-003) | `Replaced` | the new route becomes Active | UC-005 step 6 |
| `Issued` | cancel | Dispatcher | the train has not started it | `Cancelled` | claims released | UC-005 1a |
| `Active` | reach end | system | the train passed its last section | `Completed` | claims released | UC-004 step 8 |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion, named once the use case is written.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Proposed` | submit with a closed or claimed section | refuses: "Section <id> is not available"; it stays Proposed | AC-004-04 |
| `Active` | cancel | refuses: "The train is running; change its route instead" | AC-005-05 |
| `Completed` | change | refuses: "This route is finished" | AC-005-07 |
