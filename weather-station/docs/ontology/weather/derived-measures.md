---
name: DerivedMeasures
context: weather
type: domain-service
status: approved
definition: "Works out wind chill, dew point and trends from readings."
relations:
  - { verb: uses, to: Reading, from_count: "1", to_count: "1..*" }
  - { verb: gives, to: Trend, from_count: "1", to_count: "2" }
attributes:
  []
sources: [FR-004, FR-005, FR-006, NFR-003]
---

# DerivedMeasures

RULE-004 and RULE-005 hold here.
