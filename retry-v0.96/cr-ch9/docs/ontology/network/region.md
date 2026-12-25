---
name: Region
context: network
type: aggregate-root
status: approved
definition: "An area of the network controlled by exactly one dispatcher at a time, and planned as a unit."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "contains", to: TrackSection, from_count: "1", to_count: "1..*", kind: aggregation }
  - { verb: "borders", to: NeighbourTrafficSystem, from_count: "0..*", to_count: "0..*" }
attributes: 
  - { name: regionId, type: "id", required: true }
  - { name: name, type: "text", required: true }
  - { name: controller, type: "dispatcher id", required: true }
  - { name: offeredTo, type: "dispatcher id, optional", required: true }
  - { name: latenessMargin, type: "minutes", required: true }
  - { name: status, type: "state", required: true }
sources: [FR-014, FR-015, FR-022, FR-023]
open_questions: 
  - "OPEN-007: how many regions and dispatchers"
---

# Region

An area of the network controlled by exactly one dispatcher at a time, and planned as a unit.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Who controls the region changes on its own, and every route, order and closure checks it. | a value on each section: control must move for the whole region at once | railML infrastructure areas (unverified); common practice in control centres |
| Aggregate root | Region | Its controller and a pending handover must change together. |  |  |

## Built as

Stored in table `net_region` of the [network data](../../architecture/data/network.md); served by the [network operations](../../architecture/api/network.md), in the network hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/region-states.puml) and each use case's own state diagram draw from it, and name the same states. Before the use cases exist, each move cites the requirement that asks for it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Controlled` | one dispatcher controls it | no |
| `HandoverOffered` | its controller has offered it to another dispatcher; the controller still controls it | no |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | assign | System operator |  | `Controlled` |  | FR-023 |
| `Controlled` | offer | Dispatcher | the offerer controls it | `HandoverOffered` |  | UC-007 step 2 |
| `HandoverOffered` | accept | Dispatcher | the dispatcher offered to accepts | `Controlled` | controller changes; ControlHandedOver sent | UC-007 step 5 |
| `HandoverOffered` | decline or take back | Dispatcher |  | `Controlled` | controller unchanged | UC-007 3a, 3b |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion, named once the use case is written.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Controlled` | route, order or closure by another dispatcher | refuses: "You do not control this region"; logged | AC-007-05 |
| `HandoverOffered` | accept by a dispatcher not offered | refuses: "This region was not offered to you" | AC-007-04 |
