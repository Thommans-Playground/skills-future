---
name: MovementOrder
context: protection
type: aggregate-root
status: approved
definition: "An instruction to one train to slow to a speed, stop or hold, given by a dispatcher or by the system's automatic stop, in force until a dispatcher releases it."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "applies to", to: Train, from_count: "0..*", to_count: "1" }
  - { verb: "may answer", to: Conflict, from_count: "0..*", to_count: "0..1" }
attributes: 
  - { name: orderId, type: "id", required: true }
  - { name: trainId, type: "Train id", required: true }
  - { name: kind, type: "slow, stop, hold, automatic stop", required: true }
  - { name: speed, type: "mph, for slow", required: true }
  - { name: givenBy, type: "dispatcher id or system", required: true }
  - { name: status, type: "state", required: true }
sources: [FR-026, FR-027, FR-028, FR-030]
open_questions: 
  - "OPEN-017: whether a dispatcher may brake a train whose cab does not answer"
life_out: [change]
---

# MovementOrder

An instruction to one train to slow to a speed, stop or hold, given by a dispatcher or by the system's automatic stop, in force until a dispatcher releases it.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Given, acknowledged and released on its own, and recorded. | an attribute of Train: a train may have an order history | ETCS emergency stop message (unverified) |
| Aggregate root | MovementOrder | Its kind and status change together. |  |  |

## Built as

Stored in table `prt_movement_order` of the [protection data](../../architecture/data/protection.md); served by the [protection operations](../../architecture/api/protection.md), in the protection hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/movement-order-states.puml) and each use case's own state diagram draw from it, and name the same states. Before the use cases exist, each move cites the requirement that asks for it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Issued` | sent to the train, awaiting the engineer's acknowledgement | no |
| `InForce` | acknowledged, or applied by the onboard computer for an automatic stop | no |
| `Released` | released by the controlling dispatcher | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | order | Dispatcher | controls the region (RULE-004) | `Issued` | sent onboard | UC-009 step 2 |
| (new) | stop automatically | system | braking point reached (RULE-007) | `InForce` | brakes commanded | UC-008 5a |
| `Issued` | acknowledge | Train engineer |  | `InForce` |  | UC-009 step 4 |
| `InForce` | release | Dispatcher | controls the region; no conflict remains (RULE-008) | `Released` |  | UC-010 step 3 |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion, named once the use case is written.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `InForce` | release while a conflict remains | refuses: "A conflict remains for this train"; the order stays in force | AC-010-02 |
| `InForce` | release by a dispatcher not in control | refuses: "You do not control this region" | AC-010-02 |

Out of its life on purpose (assumed, in the usecase step): changing an order in force (`change`). A stricter order replaces it (UC-009 1c) and a release ends it (UC-010), so the record of what the engineer acknowledged is never altered.
