---
name: Display
context: devices
type: external-system
status: approved
definition: "The LCD graphic display."
relations:
  - { verb: shows, to: WeatherReport, from_count: "1", to_count: "0..1" }
attributes:
  []
sources: [FR-008]
---

# Display

Reached only through its adapter.
