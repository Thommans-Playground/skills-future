---
id: RULE-010
name: Water poured to calibrate is not rain
context: weather
status: draft
statement: "While the rain gauge is being calibrated, every tip it makes counts toward the Calibration only and is never added to RainfallTotal."
applies_to: [Sensor, Calibration, RainfallTotal]
satisfies: [FR-009, FR-016, FR-017]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-010: wind speed may need a per-boom factor"
  - "OPEN-011: should calibrating be guarded"
  - "OPEN-013: the Sensor ranges are assumed"
  - "OPEN-017: a key for rain on the given keypad"
  - "OPEN-014: which rainfall is shown"
  - "OPEN-018: a blocked rain gauge looks like a dry day"
  - "OPEN-019: snow and ice in the rain gauge"
---

# RULE-010: Water poured to calibrate is not rain

Calibrating pours a known amount of water through the gauge, often 10 mm or more. Counted as rain, it would show a
shower that never fell and could become the day's rainfall high.
