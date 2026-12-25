---
name: TrafficPlan
context: planning
type: aggregate-root
status: approved
definition: "The services planned for one region over one period, which dispatchers draw train routes from once it is published."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "contains", to: PlannedService, from_count: "1", to_count: "0..*", kind: composition }
  - { verb: "covers", to: Region, from_count: "0..*", to_count: "1" }
attributes: 
  - { name: planId, type: "id", required: true }
  - { name: regionId, type: "Region id", required: true }
  - { name: periodStart, type: "date-time", required: true }
  - { name: periodEnd, type: "date-time", required: true }
  - { name: status, type: "state", required: true }
  - { name: copiedFrom, type: "plan id, optional", required: true }
sources: [FR-001, FR-002, FR-003, FR-004, FR-005]
open_questions: 
  - "OPEN-011: how many planned services a plan may hold"
---

# TrafficPlan

The services planned for one region over one period, which dispatchers draw train routes from once it is published.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | The plan is checked, published and withdrawn as a whole; its services only make sense inside it. | entity under Region: a region has many plans over time, each with its own life | TAP TSI path request and timetable (unverified); railML timetable (unverified) |
| Aggregate root | TrafficPlan | Its services must be conflict-free together (RULE-001), so they are saved in one transaction with it. |  |  |

## Built as

Stored in table `pln_traffic_plan` of the [planning data](../../architecture/data/planning.md); served by the [planning operations](../../architecture/api/planning.md), in the planning hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/traffic-plan-states.puml) and each use case's own state diagram draw from it, and name the same states. Before the use cases exist, each move cites the requirement that asks for it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Draft` | being built or changed by the planner | no |
| `Checked` | checked with no conflict; any change sends it back to Draft | no |
| `Published` | the plan dispatchers route from for its region and period | no |
| `Withdrawn` | no new route is drawn from it; kept for the record | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | build | Traffic planner |  | `Draft` |  | UC-003 step 1 |
| (new) | copy | Traffic planner | the source plan is for the same region | `Draft` | services copied | UC-003 step 1 |
| `Draft` | check | Traffic planner | no two services conflict (RULE-001) | `Checked` |  | UC-003 step 4 |
| `Draft` | check | Traffic planner | conflicts found | `Draft` | conflicts listed | UC-003 4a |
| `Checked` | change | Traffic planner |  | `Draft` |  | UC-003 *b |
| `Checked` | publish | Traffic planner | no other published plan for the same region overlaps its period | `Published` | TrafficPlanPublished sent | UC-003 step 5 |
| `Published` | withdraw | Traffic planner |  | `Withdrawn` |  | UC-003 6a |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion, named once the use case is written.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Draft` | publish | refuses: "Check the plan before publishing it"; it stays Draft | AC-003-05 |
| `Published` | change | refuses: "A published plan cannot be changed; withdraw it and publish a corrected copy" | AC-003-12 |
| `Withdrawn` | publish | refuses: "A withdrawn plan cannot be published again; copy it" | AC-003-05 |
