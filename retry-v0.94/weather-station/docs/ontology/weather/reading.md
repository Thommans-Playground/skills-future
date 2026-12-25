---
name: Reading
context: weather
type: value-object
status: approved
definition: "One corrected value of one MeasurementKind, at one moment, or the fact that it is missing."
aliases: [observation, sample]
not_to_be_confused_with:
  - { name: Extreme, because: "an Extreme is the highest or lowest Reading kept over 24 hours" }
relations:
  - { verb: is of, to: MeasurementKind, from_count: "0..*", to_count: "1" }
attributes:
  - { name: kind, type: MeasurementKind, required: true }
  - { name: value, type: "number in SI units, or missing", required: true }
  - { name: takenAt, type: datetime, required: true }
sources: [FR-001, FR-012, NFR-001, NFR-005]
open_questions: []
---

# Reading

What a Sensor said, corrected by its Calibration, in SI units (RULE-007), with the time from the Clock. A missing
Reading carries no value and is never counted (RULE-002, RULE-003).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Fixed once taken, and defined by its values | entity: no Reading is ever changed or followed on its own | OGC Observations and Measurements, W3C SOSA `sosa:Observation` (result, phenomenon time, observed property) |
| Missing as a value | a Reading that says missing | Lets the display and the extremes treat a failure the same everywhere | no Reading at all: every reader would have to guess why | VBench only: the brief has no failure rule |
