---
name: RouteIssued
context: planning
type: domain-event
status: approved
definition: "A checked route was issued to a train."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: routeId, type: "id", required: true }
  - { name: trainId, type: "id", required: true }
  - { name: sections, type: "list", required: true }
sources: [FR-008]
open_questions: []
---

# RouteIssued

A checked route was issued to a train.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Protection and the display need each issued route without planning calling them. | a call | common practice |
