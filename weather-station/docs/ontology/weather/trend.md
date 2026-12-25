---
name: Trend
context: weather
type: value-object
status: approved
definition: "Whether a measurement is rising, steady or falling over a set period."
relations:
  - { verb: is worked out from, to: Reading, from_count: "1", to_count: "2..*" }
attributes:
  - { name: direction, type: rising, steady or falling, required: true }
  - { name: period, type: hours, required: true }
sources: [FR-006]
open_questions:
  - "OPEN-003: over what period?"
---

# Trend


