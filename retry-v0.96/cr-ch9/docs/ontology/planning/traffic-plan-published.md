---
name: TrafficPlanPublished
context: planning
type: domain-event
status: approved
definition: "A traffic plan was published for its region and period."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: planId, type: "id", required: true }
  - { name: regionId, type: "id", required: true }
  - { name: period, type: "date-time range", required: true }
sources: [FR-003]
open_questions: []
---

# TrafficPlanPublished

A traffic plan was published for its region and period.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Dispatchers' route drawing reacts to it without asking planning. | a call: planning need not know who listens | common practice |
