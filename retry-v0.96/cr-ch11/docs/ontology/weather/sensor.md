---
name: Sensor
context: weather
type: aggregate-root
status: draft
life_out: [make, see]
definition: "One measuring device of the station, as the software knows it: what it measures, its calibration and whether it is working."
aliases: [probe]
not_to_be_confused_with:
  - { name: SensorHardware, because: "SensorHardware is the physical device outside the software; Sensor is the software's record of it" }
relations:
  - { verb: measures, to: MeasurementKind, from_count: "1", to_count: "1" }
  - { verb: has, to: Calibration, from_count: "1", to_count: "0..1", kind: composition }
  - { verb: produces, to: Reading, from_count: "1", to_count: "0..*" }
  - { verb: reads, to: SensorHardware, from_count: "1", to_count: "1", kind: dependency }
attributes:
  - { name: kind, type: MeasurementKind, required: true }
  - { name: calibration, type: Calibration, required: false }
  - { name: state, type: "Unchecked | Working | Failed", required: true }
  - { name: possibleRange, type: "low..high in SI units", required: true }
sources: [FR-001, FR-009, FR-012, FR-014, FR-015, FR-016, REQ-005]
open_questions:
  - "OPEN-010: wind speed from the cup counter may need a per-boom factor"
  - "OPEN-018: a blocked rain gauge looks like a dry day"
  - "OPEN-021: the rain gauge's range of 0 to 2 tips in a second is assumed"
---

# Sensor

The station has one Sensor for each thing it measures: temperature, barometric pressure, humidity, wind speed, wind
direction (the wind boom gives two Sensors) and rainfall (the rain gauge). The rain gauge's raw value is the nominal
rain of the tips counted in one second, 0.254 mm a tip (CTX-014); a second with no tip is a Reading of 0.0 mm, not a
failure. Its possible range is 0 to 2 tips in a second (OPEN-021). Only a counter that does not answer makes it
`Failed`: a blocked funnel gives no tips and cannot be told from a dry day (OPEN-018). It holds what must stay true together: the Sensor's calibration, its
state and the range a reading may have. A replaced device keeps the Sensor but starts it again as `Unchecked`, with no
calibration (RULE-001).

One Sensor per measurement kind (CTX-008); a second sensor of the same kind, such as indoors and outdoors, is not in the
brief (Asked, in the [index](../README.md)).

## Built as

Kept in record `ws_sensor` of the [weather data](../../architecture/data/weather.md); its rules live in the core of the
[weather hexagon](../../architecture/hexagons.md#weather).

## Life left out

- **Make:** the six Sensors are fixed by the hardware the station has (CTX-004, CTX-005, CTX-014); a new kind of sensor is a new adapter and a code change (NFR-006), not something a person does at the keypad.
- **See:** no one needs to view a Sensor on its own; its state shows as missing values (UC-002, UC-007) and its Reading when calibrating (UC-004).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | It has its own identity and state that last across readings, and its calibration must change with it in one save | entity under a Station root: nothing else must stay consistent with a Sensor in the same save | W3C SOSA/SSN `sosa:Sensor`; WMO WIGOS instrument metadata |
| Calibration inside | composition | A calibration means nothing without its Sensor and goes when the device is replaced | a separate root: it would let a calibration outlive its device | WIGOS keeps calibration with the instrument |

## Lifecycle

The table is the record. The [state diagram](diagrams/sensor-states.puml) draws from it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Unchecked` | Not yet heard from since start-up or since it was replaced | no |
| `Working` | Its last reading was in range | no |
| `Failed` | It gave no reading, or one outside its possible range (RULE-002) | no |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | power on | timer | | `Unchecked` | calibration restored from the store | UC-007 step 1 |
| `Unchecked` | reading in range | timer | RULE-002 | `Working` | | UC-007 step 3; UC-001 step 3 |
| `Unchecked` | no reading, or out of range | timer | RULE-002 | `Failed` | shown as missing | UC-007 3a; UC-001 3a |
| `Working` | no reading, or out of range | timer | RULE-002 | `Failed` | shown as missing; not counted in extremes | UC-001 3a |
| `Failed` | reading in range | timer | RULE-002 | `Working` | shown again | UC-001 step 3 |
| `Working` | calibrate | maintainer | RULE-008 | `Working` | calibration replaced | UC-004 step 6 |
| `Working` | calibrate the rain gauge | maintainer | RULE-008, RULE-010 | `Working` | calibration replaced by a factor; tips while calibrating are not rain | UC-004 4b, step 6 |
| `Working` | replace (clear calibration) | maintainer | | `Unchecked` | calibration cleared | UC-008 step 5 |
| `Failed` | replace (clear calibration) | maintainer | | `Unchecked` | calibration cleared | UC-008 step 5 |

### Refused moves

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Failed` or `Unchecked` | calibrate | refuses: shows "NO READING"; `ENTER` does nothing, only clearing (`MODE`) or `CANCEL` work; the Sensor stays as it was | AC-004-03 |
| `Working` (rain gauge) | calibrate with no tip counted | refuses: shows "CAL RAIN NO TIPS"; the Calibration stays as it was | AC-004-09 |
| `Working` (rain gauge) | calibrate to a factor outside 0.8 to 1.2 | refuses: shows "OUT OF RANGE"; the Calibration stays as it was | AC-004-10 |
