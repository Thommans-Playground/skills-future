---
id: RULE-001
name: A calibration corrects every reading
context: weather
status: draft
statement: "Every Reading from a Sensor with a Calibration equals its raw value plus the Calibration offset, except the rain gauge's, which equals its raw value times the Calibration factor; a Sensor with none gives its raw value."
applies_to: [Sensor, Calibration, Reading]
satisfies: [FR-009, FR-015, FR-016]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-010: wind speed may need a per-boom factor"
  - "OPEN-011: should calibrating be guarded"
  - "OPEN-013: the Sensors' ranges are assumed"
  - "OPEN-017: a key for rain on the given keypad"
  - "OPEN-018: a blocked rain gauge looks like a dry day"
  - "OPEN-019: snow and ice in the rain gauge"
---

# RULE-001: A calibration corrects every reading

Without it, a known error stays in every reading; a cleared calibration (FR-015) is simply "none". The rain gauge's
error is a share of the rain, so it is corrected by a factor, never an offset: an offset would make rain on a dry day.
