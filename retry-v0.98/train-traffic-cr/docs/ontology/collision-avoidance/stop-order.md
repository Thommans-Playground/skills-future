---
name: StopOrder
context: collision-avoidance
type: value-object
status: approved
definition: "A dispatcher's order that a train stop, given during a threatened collision."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: train, type: "train number", required: true }
  - { name: by, type: "dispatcher", required: true }
  - { name: at, type: "time", required: true }
sources: [FR-015]
open_questions: []
---

# StopOrder

A dispatcher's order that a train stop, given during a threatened collision.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Defined by its values; kept within its collision. | — | VBench only |

## Built as

Stored in table `ca_stop_order` of the [collision-avoidance data](../../architecture/data/collision-avoidance.md); served by the [collision-service API](../../architecture/api/collision-service.md).
