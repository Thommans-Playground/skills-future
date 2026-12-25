---
name: MeasurementKind
context: weather
type: value-object
status: approved
definition: "What is measured or derived: temperature, pressure, humidity, wind speed, wind direction, wind chill, dew point, temperature trend or pressure trend."
aliases: [measurement, observed property]
not_to_be_confused_with:
  - { name: Reading, because: "a Reading is one value of a MeasurementKind" }
relations: []
attributes:
  - { name: name, type: "one of the nine kinds", required: true }
  - { name: primary, type: boolean, required: true }
  - { name: derived, type: boolean, required: true }
sources: [FR-001, FR-006, FR-007, CTX-008]
open_questions: ["OPEN-001: which value a wind high or low is taken on"]
---

# MeasurementKind

The brief's "eight measurements" are the four primaries (temperature, pressure, humidity, wind, where wind is speed with
direction, CTX-008) and the four derived kinds (wind chill, dew point, temperature trend, pressure trend). Only the
primaries have 24-hour extremes.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A fixed list, defined by its name | entity: nothing about a kind changes | SOSA `sosa:ObservableProperty` |
| Wind as one primary | speed and direction count as one measurement | Makes the brief's "four primary" and "eight" add up | five primaries: the brief's counts would not hold (OPEN-001) | VBench only |
