---
name: RouteStep
context: routing
type: value-object
status: approved
definition: "One track section of a route, with the time the train is to enter and leave it."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "uses", to: TrackSection, from_count: "0..*", to_count: "1" }
attributes:
  - { name: section, type: "section id", required: true }
  - { name: enter, type: "time", required: true }
  - { name: leave, type: "time", required: true }
sources: [FR-003]
open_questions: []
---

# RouteStep

One track section of a route, with the time the train is to enter and leave it.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Defined by its section and times; it has no life of its own. | entity: nothing refers to one step by itself | ERTMS/ETCS movement authority and braking curves |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).
