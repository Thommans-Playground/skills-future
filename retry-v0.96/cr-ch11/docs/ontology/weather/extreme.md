---
name: Extreme
context: weather
type: value-object
status: draft
definition: "The highest or lowest value of one primary MeasurementKind in the window, or the highest rain rate, with the time it happened."
aliases: [high, low]
not_to_be_confused_with: []
relations: []
attributes:
  - { name: kind, type: MeasurementKind, required: true }
  - { name: which, type: "high | low; high only for rainfall", required: true }
  - { name: value, type: "number in SI units; for rainfall a rain rate in mm/h", required: true }
  - { name: at, type: datetime, required: true }
  - { name: windDirection, type: "compass point, for a wind extreme only", required: false }
sources: [FR-006, FR-008, FR-019, FR-020]
open_questions: ["OPEN-001: which value a wind high or low is taken on", "OPEN-015: what the rainfall high is"]
---

# Extreme

What the keypad lookup shows: "TEMP LOW -3.2 °C at 05:10", or "RAIN HIGH 6.4 MM/H 03:59". DailyExtremes keeps the
primaries' Extremes; RainfallTotal keeps the rainfall high (RULE-009).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Recomputed from the window; defined by its values | entity: it has no life of its own | VBench only |
