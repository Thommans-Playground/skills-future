---
name: NonVolatileStore
context: weather
type: external-system
status: draft
definition: "Storage that keeps its contents when the power goes."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: keeps, to: DailyExtremes, from_count: "1", to_count: "1" }
  - { verb: keeps, to: RainfallTotal, from_count: "1", to_count: "1" }
  - { verb: keeps, to: StationSettings, from_count: "1", to_count: "1" }
  - { verb: keeps, to: Calibration, from_count: "1", to_count: "0..*" }
attributes: []
sources: [FR-013, FR-021, CTX-010]
open_questions: []
---

# NonVolatileStore

Holds DailyExtremes, each Sensor calibration and StationSettings.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Bought hardware the station drives but does not own (CTX-009) | part of the model: its make would leak into the core | ports and adapters (hexagonal architecture) |
