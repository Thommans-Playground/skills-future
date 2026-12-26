---
name: PlannedPath
context: routing
type: entity
aggregate: TrafficPlan
status: approved
definition: "One train's planned path through a region in a traffic plan: the sections it is to use and when."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "is for", to: Train, from_count: "0..*", to_count: "1" }
  - { verb: "uses", to: TrackSection, from_count: "0..*", to_count: "1..*" }
attributes:
  - { name: train, type: "train number", required: true }
  - { name: steps, type: "list of section and time", required: true }
sources: [FR-001, FR-003]
open_questions: []
---

# PlannedPath

One train's planned path through a region in a traffic plan: the sections it is to use and when.

Rules: RULE-002.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | entity | It belongs to one plan and is checked with the others in it. | value-object: a path is changed in place while the plan is a draft | railML 3 timetable |
| Aggregate root | TrafficPlan | It is saved with its TrafficPlan. | | railML 3 timetable |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).

## Built as

Stored in table `ro_planned_path` of the [routing data](../../architecture/data/routing.md); served by the [routing-service API](../../architecture/api/routing-service.md).
