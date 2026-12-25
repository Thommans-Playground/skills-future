---
name: PlannedService
context: planning
type: entity
aggregate: TrafficPlan
status: approved
definition: "One train service in a traffic plan: its origin, destination, stops and timetabled times, and the track sections it is expected to use."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "claims", to: TrackSection, from_count: "0..*", to_count: "1..*" }
attributes: 
  - { name: serviceId, type: "id", required: true }
  - { name: origin, type: "place", required: true }
  - { name: destination, type: "place", required: true }
  - { name: stops, type: "list of place and time", required: true }
  - { name: sectionsClaimed, type: "list of section id and time window", required: true }
sources: [FR-001, FR-002, FR-006]
open_questions: []
---

# PlannedService

One train service in a traffic plan: its origin, destination, stops and timetabled times, and the track sections it is expected to use.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | entity | It has its own identity: a route is drawn from a named service. | value-object: two services with the same times are still different trains | railML timetable train part (unverified) |
| Aggregate root | TrafficPlan | Conflicts are judged across all services of one plan. |  |  |

## Built as

Stored in table `pln_planned_service` of the [planning data](../../architecture/data/planning.md); served by the [planning operations](../../architecture/api/planning.md), in the planning hexagon on the [hexagons page](../../architecture/hexagons.md).
