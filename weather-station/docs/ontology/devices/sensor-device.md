---
name: SensorDevice
context: devices
type: external-system
status: approved
definition: "The hardware behind a sensor: a remote sensor, the wind vane or the cup counter."
relations:
  - { verb: feeds, to: Sensor, from_count: "1", to_count: "1" }
attributes:
  []
sources: [FR-001, FR-002, FR-003, NFR-001]
---

# SensorDevice

Reached only through its adapter.
