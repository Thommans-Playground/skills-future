---
name: OrbitClockSolution
context: navigation
type: value-object
status: draft
definition: "The estimate of one satellite's orbit and clock offset at an epoch, with its expected accuracy, from which a navigation message is made."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: satellite, type: "Satellite id", required: true }
  - { name: epoch, type: "time", required: true }
  - { name: ephemeris, type: "orbit parameters", required: true }
  - { name: clockBias, type: "seconds", required: true }
  - { name: clockDrift, type: "seconds per second", required: true }
  - { name: expectedError, type: "metres", required: true }
sources: [FR-002, FR-003, NFR-005]
open_questions: []
---

# OrbitClockSolution

The estimate of one satellite's orbit and clock offset at an epoch, with its expected accuracy, from which a navigation message is made.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | It is defined by its numbers; a new estimate replaces the old one rather than changing it. | entity: nobody tracks one estimate's history; the message that carries it does | orbit determination and time synchronisation practice, general knowledge |
