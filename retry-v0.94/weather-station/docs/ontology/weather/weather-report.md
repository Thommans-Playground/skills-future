---
name: WeatherReport
context: weather
type: value-object
status: approved
definition: "Everything the display shows at once: the eight measurements, each possibly missing, and the time and date."
aliases: [the display]
not_to_be_confused_with:
  - { name: Display, because: "Display is the LCD device; WeatherReport is what is drawn on it" }
relations:
  - { verb: shows, to: Reading, from_count: "1", to_count: "5" }
  - { verb: shows, to: Trend, from_count: "1", to_count: "2" }
attributes:
  - { name: values, type: "eight values, each in the chosen Units or missing", required: true }
  - { name: time, type: datetime, required: true }
sources: [FR-007, FR-011, NFR-001]
open_questions: []
---

# WeatherReport

Built fresh each second from the latest Readings, the derived values and the Clock, converted to the chosen Units at
the last moment (RULE-007).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A snapshot, rebuilt each time | entity: nothing follows a report over time | VBench only |
