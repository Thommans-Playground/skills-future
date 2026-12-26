---
name: NavstarGps
context: train-tracking
type: external-system
status: approved
definition: "The Navstar GPS satellite service, read through receivers on trains."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "provides", to: SensorReading, from_count: "1", to_count: "0..*" }
attributes: []
sources: [FR-007]
open_questions:
  - "OPEN-002: where GPS cannot reach"
---

# NavstarGps

The Navstar GPS satellite service, read through receivers on trains.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | An outside service (CTX-012). | — | — |
