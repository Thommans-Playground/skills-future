---
name: MeasurementKind
context: weather
type: value-object
status: draft
definition: "What is measured or derived: temperature, pressure, humidity, wind speed, wind direction, rainfall, wind chill, dew point, temperature trend or pressure trend."
aliases: [measurement, observed property]
not_to_be_confused_with:
  - { name: Reading, because: "a Reading is one value of a MeasurementKind" }
relations: []
attributes:
  - { name: name, type: "one of the ten kinds", required: true }
  - { name: primary, type: boolean, required: true }
  - { name: derived, type: boolean, required: true }
  - { name: addsUp, type: "boolean: true for rainfall only, whose value is an amount summed over time", required: true }
sources: [FR-001, FR-006, FR-016, FR-018, CTX-008]
open_questions: ["OPEN-001: which value a wind high or low is taken on"]
---

# MeasurementKind

The brief's "eight measurements" are the four primaries (temperature, pressure, humidity, wind, where wind is speed with
direction, CTX-008) and the four derived kinds (wind chill, dew point, temperature trend, pressure trend). Rainfall,
added by CR-001, is the ninth measurement shown: measured, not derived, and not a primary, because it adds up over
time. Only the primaries have a 24-hour high and low; rainfall has a 24-hour total and a highest rain rate
(RainfallTotal, RULE-009).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A fixed list, defined by its name | entity: nothing about a kind changes | SOSA `sosa:ObservableProperty` |
| Rainfall not a primary | measured, adds up, kept apart from the four primaries | An amount over time has no meaningful low, and its high is a rate, not a Reading; keeping it out leaves the brief's "four primary" (CTX-008) and FR-006 true | a fifth primary with a high and a low: a low of rainfall is always nothing, and FR-006 would change | WMO and SOSA treat precipitation amount as an observed property accumulated over a period |
| Wind as one primary | speed and direction count as one measurement | Makes the brief's "four primary" and "eight" add up | five primaries: the brief's counts would not hold (OPEN-001) | VBench only |
