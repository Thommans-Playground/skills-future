---
name: Units
context: weather
type: value-object
status: draft
definition: "Metric or imperial: how values are shown, never how they are kept."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: system, type: "metric | imperial", required: true }
sources: [FR-011, FR-018]
open_questions: ["OPEN-016: rainfall units on their own switch or not"]
---

# Units

Metric shows °C, hPa, km/h, mm and mm/h; imperial shows °F, inHg, mph, in and in/h. Humidity is % in both (RULE-007).
Rainfall follows the same choice: there is no separate switch for it (assumed, OPEN-016).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | One of two values | a unit per measurement: more choice than anyone asked for | VBench only |
