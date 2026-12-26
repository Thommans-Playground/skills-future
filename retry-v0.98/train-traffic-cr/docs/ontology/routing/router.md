---
name: Router
context: routing
type: domain-service
status: approved
definition: "Draws up a route for a train from the network, the traffic plan and the reservations."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "draws up", to: Route, from_count: "1", to_count: "0..*", kind: dependency }
attributes: []
sources: [FR-003, FR-006]
open_questions: []
---

# Router

Draws up a route for a train from the network, the traffic plan and the reservations.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-service | Drawing a route reads several aggregates and belongs to none. | a method on Route: a route cannot see the other routes | VBench only |
