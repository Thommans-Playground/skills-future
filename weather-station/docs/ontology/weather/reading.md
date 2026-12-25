---
name: Reading
context: weather
type: value-object
status: approved
definition: "One corrected value from a sensor, with when it was taken, or none when the sensor gave nothing good."
relations:
  - { verb: is taken by, to: Sensor, from_count: "0..*", to_count: "1" }
attributes:
  - { name: kind, type: measurement kind, required: true }
  - { name: value, type: number in standard units, required: false }
  - { name: takenAt, type: date and time, required: true }
sources: [FR-001, FR-002, FR-003, FR-013]
---

# Reading

Kept in standard units (Celsius, hPa, km/h); converted only for the display (FR-012).
