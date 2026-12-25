---
id: RULE-008
name: A calibration may not push a reading out of its range
context: weather
status: approved
statement: "A Calibration is accepted only when the reference value entered is inside its Sensor's possible range."
applies_to: [Sensor, Calibration]
satisfies: [FR-009]
enforced_in: []
proved_by: []
open_questions: ["OPEN-010: wind speed may need a per-boom factor", "OPEN-011: should calibrating be guarded", "OPEN-013: the Sensors' ranges are assumed"]
---

# RULE-008: A calibration may not push a reading out of its range

A typing slip could otherwise make every later Reading missing or wrong.
