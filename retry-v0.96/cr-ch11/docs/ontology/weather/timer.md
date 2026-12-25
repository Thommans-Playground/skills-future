---
name: Timer
context: weather
type: external-system
status: approved
definition: "The hardware timer that interrupts every 1/60 second."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: paces, to: Sensor, from_count: "1", to_count: "1..*" }
attributes: []
sources: [NFR-002, NFR-005, CTX-003]
open_questions: []
---

# Timer

Each interrupt is one tick: the beat every scheduled piece of work keeps time to.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Bought hardware the station drives but does not own (CTX-009) | part of the model: its make would leak into the core | ports and adapters (hexagonal architecture) |
