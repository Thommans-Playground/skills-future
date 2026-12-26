---
name: LocationSensor
context: train-tracking
type: external-system
status: approved
definition: "One of the system's own sensors that locate a train: trackside detectors or onboard odometry (examples, assumed)."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: []
sources: [FR-007, FR-008]
open_questions:
  - "OPEN-002: what the system's own location sensors are"
---

# LocationSensor

One of the system's own sensors that locate a train: trackside detectors or onboard odometry (examples, assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Existing equipment (CTX-011). | — | VBench only |
