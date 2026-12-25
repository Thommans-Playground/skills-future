---
name: StationSettings
context: weather
type: aggregate-root
status: approved
definition: "The user's choices: the units shown for temperature, pressure and wind speed."
relations:
  - { verb: shapes, to: WeatherReport, from_count: "1", to_count: "0..*" }
attributes:
  - { name: units, type: a unit per kind, required: true }
life_out: [make, change, remove]
sources: [FR-012, FR-014]
open_questions:
  - "OPEN-001: which units, and the default?"
---

# StationSettings

## Life

Made with default units at start-up (UC-006); changed one unit at a time (UC-005, "choose"); no reset to defaults. Agreed out by the user, 2026-12-25.
