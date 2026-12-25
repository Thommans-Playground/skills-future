---
name: StationSettings
context: weather
type: aggregate-root
status: draft
definition: "The user's choices: the units shown for temperature, pressure and wind speed."
relations:
  - { verb: shapes, to: WeatherReport, from_count: "1", to_count: "0..*" }
attributes:
  - { name: units, type: a unit per kind, required: true }
sources: [FR-012, FR-014]
open_questions:
  - "OPEN-001: which units, and the default?"
---

# StationSettings


