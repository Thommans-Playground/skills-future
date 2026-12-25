---
id: RULE-001
name: A calibration corrects every reading
context: weather
status: approved
statement: "Every Reading from a Sensor with a Calibration equals its raw value plus the Calibration offset; a Sensor with none gives its raw value."
applies_to: [Sensor, Calibration, Reading]
satisfies: [FR-009, FR-015]
enforced_in: []
proved_by: []
open_questions: ["OPEN-010: wind speed may need a per-boom factor", "OPEN-011: should calibrating be guarded", "OPEN-013: the Sensors' ranges are assumed"]
---

# RULE-001: A calibration corrects every reading

Without it, a known error stays in every reading; a cleared calibration (FR-015) is simply "none".
