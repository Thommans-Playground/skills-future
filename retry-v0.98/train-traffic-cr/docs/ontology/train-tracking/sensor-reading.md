---
name: SensorReading
context: train-tracking
type: value-object
status: approved
definition: "One raw reading from a GPS receiver or one of the system's own location sensors."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "comes from", to: LocationSensor, from_count: "0..*", to_count: "1" }
attributes:
  - { name: source, type: "gps | trackside | onboard", required: true }
  - { name: value, type: "raw", required: true }
  - { name: at, type: "time", required: true }
sources: [FR-007]
open_questions: []
---

# SensorReading

One raw reading from a GPS receiver or one of the system's own location sensors.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Input to a fix, kept only by its values. | — | VBench only |
