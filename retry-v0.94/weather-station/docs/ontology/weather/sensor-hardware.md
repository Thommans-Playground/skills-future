---
name: SensorHardware
context: weather
type: external-system
status: approved
definition: "The physical sensors: the remote temperature, pressure and humidity sensors, and the wind boom with its 16-point vane and its cups that pulse a counter."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: []
sources: [FR-001, CTX-004, CTX-005, REQ-005]
open_questions: []
---

# SensorHardware

Each kind of device is read through its own adapter, so a new or different device touches only that adapter (NFR-006).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Bought hardware the station drives but does not own (CTX-009) | part of the model: its make would leak into the core | ports and adapters (hexagonal architecture) |
