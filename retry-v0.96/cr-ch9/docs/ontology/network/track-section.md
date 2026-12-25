---
name: TrackSection
context: network
type: aggregate-root
status: approved
definition: "A length of track between two boundaries that a train occupies as a unit, which can be in service or out of service."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "connects to", to: TrackSection, from_count: "1", to_count: "1..*" }
  - { verb: "is set by", to: Interlocking, from_count: "0..*", to_count: "1" }
attributes: 
  - { name: sectionId, type: "id", required: true }
  - { name: regionId, type: "Region id", required: true }
  - { name: length, type: "yards", required: true }
  - { name: speedLimit, type: "mph", required: true }
  - { name: status, type: "state", required: true }
  - { name: closedReason, type: "text, optional", required: true }
sources: [FR-007, FR-016, FR-017, FR-018]
open_questions: []
---

# TrackSection

A length of track between two boundaries that a train occupies as a unit, which can be in service or out of service.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Taken out of service and back on its own; routes and protection read it by ID. | entity under Region: closing a section must not lock the whole region | RailTopoModel net element (unverified); railML track (unverified) |
| Aggregate root | TrackSection | Its service state and reason change together. |  |  |

## Built as

Stored in table `net_track_section` of the [network data](../../architecture/data/network.md); served by the [network operations](../../architecture/api/network.md), in the network hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/track-section-states.puml) and each use case's own state diagram draw from it, and name the same states. Before the use cases exist, each move cites the requirement that asks for it.

### States

| State | Means | Ends here? |
|---|---|---|
| `InService` | trains may be routed over it | no |
| `OutOfService` | no route may be drawn over it | no |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | load from network data | System operator |  | `InService` |  | FR-016 |
| `InService` | take out of service | Dispatcher | controls its region (RULE-004) | `OutOfService` | SectionClosed sent; trains routed over it listed | UC-006 step 2 |
| `OutOfService` | return to service | Dispatcher | controls its region | `InService` |  | UC-006 step 6 |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion, named once the use case is written.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `OutOfService` | take out of service | refuses: "Section <id> is already out of service" | AC-006-03 |
| `OutOfService` | route over it | refuses: "Section <id> is not available" | AC-004-04 |
