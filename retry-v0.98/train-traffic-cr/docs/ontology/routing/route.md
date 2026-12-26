---
name: Route
context: routing
type: aggregate-root
status: approved
definition: "The track sections a train is given from its origin to its destination, with the time it is to enter each."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "is for", to: Train, from_count: "0..*", to_count: "1" }
  - { verb: "is made of", to: RouteStep, from_count: "1", to_count: "1..*", kind: composition }
  - { verb: "follows", to: PlannedPath, from_count: "0..*", to_count: "0..1" }
attributes:
  - { name: routeId, type: "id", required: true }
  - { name: train, type: "train number", required: true }
  - { name: status, type: "proposed | issued | completed | rejected | superseded", required: true }
sources: [FR-003, FR-004, FR-005, FR-006]
open_questions: []
life_out: [remove]
---

# Route

The track sections a train is given from its origin to its destination, with the time it is to enter each.

Rules: RULE-001, RULE-002, RULE-003, RULE-004.

**Out of its life here:** remove, because a finished route is kept as the record of what ran (assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | A route is proposed, approved and replaced as one thing, with its steps. | the reservations alone: they would lose the route's order and approval | ERTMS/ETCS movement authority and braking curves (a route as a movement authority) |
| Aggregate root | Route | It is its own root: what must stay consistent is inside it. | | ERTMS/ETCS movement authority and braking curves (a route as a movement authority) |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).

## Built as

Stored in table `ro_route` of the [routing data](../../architecture/data/routing.md); served by the [routing-service API](../../architecture/api/routing-service.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/route-states.puml) and each use case's own state diagram draw from it, and name the same states.

### States

| State | Means | Ends here? |
|---|---|---|
| `proposed` | drawn up, its sections held, waiting for a dispatcher | no |
| `issued` | approved and sent to the train and trackside equipment | no |
| `completed` | the train has reached its destination | yes |
| `rejected` | refused by the dispatcher | yes |
| `superseded` | replaced by a new route | yes |

### Moves

One row per allowed move. A move with no use case yet cites its requirement and is drawn dashed.

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | draw up | system | every section free for its time (RULE-001) and available (RULE-004) | `proposed` | sections reserved | UC-003 step 3 |
| `proposed` | approve | dispatcher | reservations still held | `issued` | sent to the train and trackside equipment (RULE-003) | UC-003 step 5 |
| `proposed` | reject | dispatcher |  | `rejected` | reservations released | UC-003 4a |
| `issued` | replace | dispatcher approving a new route |  | `superseded` | unused reservations released | UC-003 *a |
| `issued` | arrive | system, from the train's position |  | `completed` | reservations released | UC-003 step 6 |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `issued` | approve again | refuses: "This route is already issued."; the route stays issued | AC-003-06 |
| `rejected` | approve | refuses: "This route was rejected; draw up a new one."; the route stays rejected | AC-003-06 |
