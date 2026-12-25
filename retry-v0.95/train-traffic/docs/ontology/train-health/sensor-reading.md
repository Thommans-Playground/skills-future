---
name: SensorReading
context: train-health
type: value-object
status: approved
definition: "One value read from one sensor of a monitored unit at one moment."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: sensor, type: "name", required: true }
  - { name: value, type: "number and unit", required: true }
  - { name: at, type: "date-time", required: true }
sources: [FR-031, FR-033]
open_questions: []
---

# SensorReading

One value read from one sensor of a monitored unit at one moment.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A reading, with no life of its own. |  | ISO 13374 data acquisition (unverified) |
