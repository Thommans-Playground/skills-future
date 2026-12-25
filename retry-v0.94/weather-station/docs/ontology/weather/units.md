---
name: Units
context: weather
type: value-object
status: approved
definition: "Metric or imperial: how values are shown, never how they are kept."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: system, type: "metric | imperial", required: true }
sources: [FR-011]
open_questions: []
---

# Units

Metric shows °C, hPa, km/h; imperial shows °F, inHg, mph. Humidity is % in both (RULE-007).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | One of two values | a unit per measurement: more choice than anyone asked for | VBench only |
