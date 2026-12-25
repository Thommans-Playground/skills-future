---
name: Extreme
context: weather
type: value-object
status: approved
definition: "The highest or lowest value of one primary MeasurementKind in the window, with the time it happened."
aliases: [high, low]
not_to_be_confused_with: []
relations: []
attributes:
  - { name: kind, type: MeasurementKind, required: true }
  - { name: which, type: "high | low", required: true }
  - { name: value, type: "number in SI units", required: true }
  - { name: at, type: datetime, required: true }
  - { name: windDirection, type: "compass point, for a wind extreme only", required: false }
sources: [FR-006, FR-008]
open_questions: ["OPEN-001: which value a wind high or low is taken on"]
---

# Extreme

What the keypad lookup shows: "TEMP LOW -3.2 °C at 05:10".

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Recomputed from the window; defined by its values | entity: it has no life of its own | VBench only |
