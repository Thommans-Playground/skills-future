---
name: Telemetry
context: constellation
type: value-object
status: draft
definition: "A frame of readings a satellite sends about itself (temperatures, power, clock, attitude) at a moment."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: satellite, type: "Satellite id", required: true }
  - { name: time, type: "time", required: true }
  - { name: readings, type: "map of parameter to value", required: true }
sources: [FR-013, FR-018, NFR-021]
open_questions: []
---

# Telemetry

A frame of readings a satellite sends about itself (temperatures, power, clock, attitude) at a moment.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A frame at a moment, never changed. |  | CCSDS telemetry, unverified |
