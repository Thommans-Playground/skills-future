---
name: Display
context: weather
type: external-system
status: approved
definition: "The off-the-shelf LCD graphic display."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: draws, to: WeatherReport, from_count: "1", to_count: "1" }
attributes: []
sources: [FR-007, CTX-007]
open_questions: []
---

# Display

It draws the WeatherReport and any message; the software never depends on its make (NFR-006).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Bought hardware the station drives but does not own (CTX-009) | part of the model: its make would leak into the core | ports and adapters (hexagonal architecture) |
