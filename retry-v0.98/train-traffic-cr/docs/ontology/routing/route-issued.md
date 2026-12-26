---
name: RouteIssued
context: routing
type: domain-event
status: approved
definition: "A route has been approved and sent to its train."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: routeId, type: "id", required: true }
  - { name: train, type: "train number", required: true }
  - { name: steps, type: "list", required: true }
sources: [FR-005]
open_questions: []
---

# RouteIssued

A route has been approved and sent to its train.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Tracking, collision avoidance, monitoring and health each need the route ahead. | — | VBench only |
