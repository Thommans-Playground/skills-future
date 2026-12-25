---
name: StopCommanded
context: protection
type: domain-event
status: approved
definition: "The system commanded a train to brake to a stop."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: orderId, type: "id", required: true }
  - { name: trainId, type: "id", required: true }
sources: [FR-026]
open_questions: []
---

# StopCommanded

The system commanded a train to brake to a stop.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | The display, the record and the route react to it. | a call | common practice |
