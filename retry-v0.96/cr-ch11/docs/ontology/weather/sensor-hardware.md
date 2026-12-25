---
name: SensorHardware
context: weather
type: external-system
status: draft
definition: "The physical sensors: the remote temperature, pressure and humidity sensors, the wind boom with its 16-point vane and its cups that pulse a counter, and the tipping-bucket rain gauge whose bucket closes a contact at each tip."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: []
sources: [FR-001, FR-016, CTX-004, CTX-005, CTX-014, REQ-005]
open_questions: []
---

# SensorHardware

Each kind of device is read through its own adapter, so a new or different device touches only that adapter (NFR-006).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Bought hardware the station drives but does not own (CTX-009) | part of the model: its make would leak into the core | ports and adapters (hexagonal architecture) |
