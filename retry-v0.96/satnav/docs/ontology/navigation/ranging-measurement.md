---
name: RangingMeasurement
context: navigation
type: value-object
status: draft
definition: "One monitoring station's measurement of its distance to one satellite at one moment, from the satellite's signal."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: station, type: "GroundEquipment id", required: true }
  - { name: satellite, type: "Satellite id", required: true }
  - { name: time, type: "time", required: true }
  - { name: pseudorange, type: "metres", required: true }
  - { name: carrierPhase, type: "cycles", required: false }
sources: [FR-002, FR-004, NFR-004]
open_questions: []
---

# RangingMeasurement

One monitoring station's measurement of its distance to one satellite at one moment, from the satellite's signal.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A measurement is a fact at a moment; it is never changed, only used or discarded. | entity: no measurement has a life of its own | general knowledge |
