---
name: Trend
context: weather
type: value-object
status: approved
definition: "Whether temperature or pressure is rising, steady or falling over the previous 3 hours."
aliases: [tendency]
not_to_be_confused_with: []
relations: []
attributes:
  - { name: kind, type: "temperature | pressure", required: true }
  - { name: direction, type: "rising | steady | falling | not yet known", required: true }
sources: [FR-004]
open_questions: ["OPEN-003: trend period and how a trend is shown"]
---

# Trend

Worked out by the WeatherCalculator (RULE-006). For the first 3 hours after start-up there is not enough history, and
the Trend is "not yet known".

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Defined by its values, recomputed every time | a rate per hour: more than the brief asks (OPEN-003) | WMO pressure tendency over 3 hours |
