---
name: SignalObservation
context: integrity
type: value-object
status: draft
definition: "A monitoring station's reading of one satellite's broadcast signal, compared with what the satellite's navigation message predicts."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: station, type: "GroundEquipment id", required: true }
  - { name: satellite, type: "Satellite id", required: true }
  - { name: time, type: "time", required: true }
  - { name: observedRange, type: "metres", required: true }
  - { name: predictedRange, type: "metres", required: true }
  - { name: error, type: "metres", required: true }
sources: [FR-007, NFR-001]
open_questions: []
---

# SignalObservation

A monitoring station's reading of one satellite's broadcast signal, compared with what the satellite's navigation message predicts.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A reading at a moment, never changed. |  | general knowledge |
