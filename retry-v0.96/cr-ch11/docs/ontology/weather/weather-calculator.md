---
name: WeatherCalculator
context: weather
type: domain-service
status: approved
definition: "Works out wind chill, dew point and the two Trends from Readings."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: uses, to: Reading, from_count: "1", to_count: "0..*", kind: dependency }
  - { verb: makes, to: Trend, from_count: "1", to_count: "2" }
attributes: []
sources: [FR-002, FR-003, FR-004, NFR-003]
open_questions: []
---

# WeatherCalculator

Pure sums with no state of their own (RULE-004, RULE-005, RULE-006). A missing input gives a missing result
(RULE-002).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-service | The sums belong to no one concept: wind chill needs two Sensors | a method on Sensor or Reading: it would need another Sensor's Reading | common practice |
