---
id: RULE-008
name: A calibration may not push a reading out of its range
context: weather
status: draft
statement: "A Calibration is accepted only when the reference value entered is inside its Sensor's possible range; for the rain gauge, only when at least one tip was counted and the factor is from 0.8 to 1.2."
applies_to: [Sensor, Calibration]
satisfies: [FR-009]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-010: wind speed may need a per-boom factor"
  - "OPEN-011: should calibrating be guarded"
  - "OPEN-013: the Sensors' ranges are assumed"
  - "OPEN-021: the rain gauge factor limits are assumed"
  - "OPEN-017: a key for rain on the given keypad"
---

# RULE-008: A calibration may not push a reading out of its range

A typing slip could otherwise make every later Reading missing or wrong. For the rain gauge, a factor far from 1 means
water was spilt or the amount mistyped, not a bucket that far out.
