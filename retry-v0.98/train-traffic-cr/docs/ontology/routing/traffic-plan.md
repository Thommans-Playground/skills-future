---
name: TrafficPlan
context: routing
type: aggregate-root
status: approved
definition: "A region's plan of which trains run, on which paths and at what times, over a planning period."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "covers", to: Region, from_count: "1..*", to_count: "1" }
  - { verb: "contains", to: PlannedPath, from_count: "1", to_count: "0..*", kind: composition }
attributes:
  - { name: region, type: "Region id", required: true }
  - { name: period, type: "from, to", required: true }
  - { name: status, type: "draft | active | ended", required: true }
sources: [FR-001, FR-002]
open_questions:
  - "OPEN-010: the planning period and what a plan holds"
life_out: [remove]
---

# TrafficPlan

A region's plan of which trains run, on which paths and at what times, over a planning period.

Rules: RULE-001, RULE-002.

**Out of its life here:** remove, because an ended plan is kept as the record of what was planned (assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | A plan is checked for conflicts as a whole, so its paths are saved together. | no plan, routes only: the brief asks for planning to guide routes (REQ-003) | railML 3 timetable |
| Aggregate root | TrafficPlan | It is its own root: what must stay consistent is inside it. | | railML 3 timetable |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).

## Built as

Stored in table `ro_traffic_plan` of the [routing data](../../architecture/data/routing.md); served by the [routing-service API](../../architecture/api/routing-service.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/traffic-plan-states.puml) and each use case's own state diagram draw from it, and name the same states.

### States

| State | Means | Ends here? |
|---|---|---|
| `draft` | being drawn up by a planner | no |
| `active` | accepted; routes for its period follow it | no |
| `ended` | its period is over | yes |

### Moves

One row per allowed move. A move with no use case yet cites its requirement and is drawn dashed.

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | start a plan | traffic planner |  | `draft` |  | UC-002 step 2 |
| `draft` | submit | traffic planner | no two planned paths overlap on a section (RULE-001) | `active` |  | UC-002 step 6 |
| `active` | period ends | timer |  | `ended` |  | UC-002 *c |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `draft` | submit with a conflict | refuses: names the conflicting trains and section; the plan stays draft | AC-002-02 |
