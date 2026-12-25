---
name: RouteSection
context: planning
type: value-object
status: approved
definition: "One track section of a route with the planned time window the train is to occupy it, and whether the interlocking has set it."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: sectionId, type: "TrackSection id", required: true }
  - { name: enterAt, type: "date-time", required: true }
  - { name: leaveAt, type: "date-time", required: true }
  - { name: set, type: "yes or no", required: true }
sources: [FR-006, FR-011]
open_questions: []
---

# RouteSection

One track section of a route with the planned time window the train is to occupy it, and whether the interlocking has set it.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | It is described entirely by its section and times; a changed time is a new value. | entity: nothing refers to one route section on its own | ETCS movement authority section (unverified) |
