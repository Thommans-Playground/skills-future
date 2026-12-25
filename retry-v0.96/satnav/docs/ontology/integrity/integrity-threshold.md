---
name: IntegrityThreshold
context: integrity
type: value-object
status: draft
definition: "The largest signal error at which a satellite may still be used, beyond which it must be marked unusable."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: limit, type: "metres", required: true }
  - { name: timeToAlarm, type: "seconds", required: true }
sources: [FR-007, NFR-001]
open_questions:
  - "OPEN-002: the numeric threshold and time to alarm are not given"
---

# IntegrityThreshold

The largest signal error at which a satellite may still be used, beyond which it must be marked unusable.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A setting defined by its values. |  | ICAO alert limit, unverified |
