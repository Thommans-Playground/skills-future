---
name: Calibration
context: weather
type: value-object
status: approved
definition: "The correction applied to a sensor's raw readings, set against a known value."
relations:
  - { verb: corrects, to: Reading, from_count: "1", to_count: "0..*" }
attributes:
  - { name: offset, type: number, required: true }
  - { name: gain, type: number, required: true }
  - { name: setAt, type: date and time, required: true }
sources: [FR-010, FR-014, FR-016]
open_questions:
  - "OPEN-005: one known value (offset) or two (offset and gain)?"
---

# Calibration

Guarded by RULE-003.
