---
name: Node
context: operations
type: aggregate-root
status: approved
definition: "One computer running a capability, paired with a partner so that one is active and the other on standby."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "is paired with", to: Node, from_count: "1", to_count: "1" }
attributes: 
  - { name: nodeId, type: "id", required: true }
  - { name: capability, type: "name", required: true }
  - { name: site, type: "place", required: true }
  - { name: partner, type: "node id", required: true }
  - { name: status, type: "state", required: true }
sources: [FR-039, FR-040, FR-041, FR-042]
open_questions: []
life_out: [make, remove]
---

# Node

One computer running a capability, paired with a partner so that one is active and the other on standby.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Each node's state changes alone; the pair rule is checked across two nodes. | value-object: nodes are named and watched | common practice: active/standby pairs |
| Aggregate root | Node | Its state and role change together. |  |  |

## Built as

Stored in table `ops_node` of the [operations data](../../architecture/data/operations.md); served by the [operations operations](../../architecture/api/operations.md), in the operations hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/node-states.puml) and each use case's own state diagram draw from it, and name the same states. Before the use cases exist, each move cites the requirement that asks for it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Active` | serves its capability | no |
| `Standby` | kept in step, ready to take over | no |
| `Failed` | stopped answering | no |
| `OutOfService` | taken out by the system operator | no |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | install | System operator |  | `Standby` |  | FR-039 |
| `Standby` | take over | system | its partner failed (RULE-014) | `Active` | NodeFailed handled | UC-014 step 2 |
| `Active` | fail | system |  | `Failed` | NodeFailed sent; partner takes over | UC-014 step 2 |
| `Standby` | fail | system |  | `Failed` | NodeFailed sent | UC-014 1b |
| `Standby` | take out of service | System operator | its partner is Active | `OutOfService` |  | UC-014 4a |
| `OutOfService` | return | System operator |  | `Standby` | brought in step | UC-014 4a |
| `Failed` | repaired and returned | System operator |  | `Standby` | brought in step | UC-014 step 6 |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion, named once the use case is written.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Active` | take out of service | refuses: "Take out only a standby node" | AC-014-05 |

Out of its life on purpose (assumed, in the usecase step): installing a node (`make`) and retiring one (`remove`) are deployment steps, done outside the system; the system takes a node in as Standby once installed.
