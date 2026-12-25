---
name: Clock
context: weather
type: external-system
status: approved
definition: "The hardware clock that gives the time and date."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: stamps, to: Reading, from_count: "1", to_count: "0..*" }
attributes: []
sources: [FR-005, FR-010, CTX-006]
open_questions: []
---

# Clock

The station reads the time from it and sets it when the maintainer sets the clock.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Bought hardware the station drives but does not own (CTX-009) | part of the model: its make would leak into the core | ports and adapters (hexagonal architecture) |
