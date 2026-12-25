---
name: Sensor
context: weather
type: aggregate-root
status: approved
definition: "One measuring device as the station knows it: what it measures, its calibration, and whether it is giving good readings."
relations:
  - { verb: has, to: Calibration, from_count: "1", to_count: "0..1", kind: composition }
  - { verb: produces, to: Reading, from_count: "1", to_count: "0..*" }
  - { verb: is read through, to: SensorDevice, from_count: "1", to_count: "1" }
attributes:
  - { name: kind, type: temperature, pressure, humidity, wind direction or wind speed, required: true }
  - { name: range, type: lowest and highest it can read, required: true }
  - { name: state, type: state, required: true }
sources: [FR-001, FR-002, FR-003, FR-010, FR-013, FR-015, FR-016]
open_questions:
  - "OPEN-009: one sensor of each kind, or several (indoor and outdoor temperature)?"
---

# Sensor

One per kind for now (OPEN-009). The device behind it is reached through its adapter, so a new kind adds an adapter and nothing else (NFR-001).

## Lifecycle

### States

| State | Means | Ends here? |
|---|---|---|
| `Unchecked` | the station has just started | no |
| `Answering` | giving readings in range | no |
| `Failed` | not answering, or out of range | no |

### Transitions

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| `Unchecked` | start-up check | station | it answers | `Answering` | | FR-015 |
| `Unchecked` | start-up check | station | it does not answer | `Failed` | shown on the display | FR-015 |
| `Answering` | read | timer | no answer, or out of range (RULE-006) | `Failed` | its figures shown missing (RULE-004) | FR-013 |
| `Failed` | read | timer | a reading in range | `Answering` | | FR-013 |
| `Answering` | calibrate | user | a true value is given | `Answering` | calibration set | FR-010 |
| `Answering` | reset calibration | maintainer | | `Answering` | calibration cleared | FR-016 |

