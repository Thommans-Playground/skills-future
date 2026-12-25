---
name: WeatherReport
context: weather
type: value-object
status: approved
definition: "The eight figures and the time and date as shown at one moment, each in the chosen units or marked missing."
relations:
  - { verb: is made from, to: Reading, from_count: "1", to_count: "0..*" }
  - { verb: includes, to: Trend, from_count: "1", to_count: "2" }
attributes:
  - { name: figures, type: eight values or missing, required: true }
  - { name: at, type: date and time, required: true }
sources: [FR-008, FR-012, FR-013]
---

# WeatherReport

Made each time the display is redrawn; not stored.
