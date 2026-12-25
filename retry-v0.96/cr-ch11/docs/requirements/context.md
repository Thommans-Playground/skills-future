---
updated: 2026-12-25
status: draft
---

# System context

What every requirement is read against.

## Purpose

A weather station that measures the local weather and the rainfall by itself, works out wind chill, dew point and two
trends, keeps the 24-hour extremes and the 24-hour rainfall, and shows all of it on one always-on display. A keypad lets a person look up an extreme,
calibrate the sensors, set the clock and choose units.

## Scope and boundary

The station software is ours; the sensors, clock, timer, keypad and display are bought hardware it reads or drives.

```mermaid
flowchart LR
  W["Weather watcher"]
  M["Maintainer"]
  subgraph S["Weather station software (what we build)"]
    C["Weather monitoring"]
  end
  SN["Sensors: temperature, pressure, humidity, wind boom, rain gauge"]
  CL["Clock and 1/60 s timer"]
  KP["Keypad"]
  LCD["LCD display"]
  ST["Non-volatile store"]
  W -- "presses keys" --> KP
  M -- "calibrates, sets clock, replaces sensors" --> KP
  KP -- "key presses" --> C
  SN -- "raw values, cup pulses, vane position, bucket tips" --> C
  CL -- "time, ticks" --> C
  C -- "draws" --> LCD
  C -- "keeps extremes and settings" --> ST
```

- **In scope:** measuring, deriving, keeping 24-hour extremes and the 24-hour rainfall, the display, keypad requests, calibration, the clock,
  units, failed-sensor handling, keeping data through a power loss.
- **Out of scope:** forecasts; history beyond 24 hours; sending data to another computer or the web; clearing the
  24-hour history by hand; resetting all settings to defaults; alarms; more than one station; snowfall (OPEN-019).
- **External systems:** the sensors, the clock, the timer, the keypad, the LCD and the non-volatile store, each a
  device the station drives through its own adapter.

## Operating environment

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-001 | One station, one keypad and one display; one person at the keypad at a time | all | brief | assumed |
| CTX-002 | Runs on a PC or a handheld computer | all | brief | assumed |
| CTX-003 | A timer interrupts every 1/60 second | all | brief | assumed |
| CTX-004 | The wind vane reports one of 16 directions; the wind cups advance a counter once per turn | all | brief | assumed |
| CTX-005 | Temperature, pressure and humidity come from remote sensors | all | brief | assumed |
| CTX-006 | A hardware clock gives the time and date | all | brief | assumed |
| CTX-007 | The display is an off-the-shelf LCD graphic display | all | brief | assumed |
| CTX-008 | Wind speed and direction together count as one primary measurement; the four primaries are temperature, pressure, humidity and wind | all | assumed from the brief (OPEN-001) | assumed |
| CTX-014 | A tipping-bucket rain gauge, chosen by the customer, tips once for each 0.01 in (0.254 mm; the customer said 0.25 mm) of rain and closes a contact the station counts; it is not heated | all | customer, CR-001 (heating assumed, OPEN-019) | assumed |

## Constraints

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-009 | The hardware listed in the brief is given: the software must work with it, not choose it | all | brief | assumed |

## Assumptions and dependencies

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-010 | Some storage keeps its contents when the power goes (assumed, the brief names none) | all | assumed | assumed |
| CTX-011 | The station is switched on and left running; nobody starts or stops it except by its power | all | assumed | assumed |
| CTX-012 | People read wind chill and dew point to the nearest whole degree | all | assumed (OPEN-008) | assumed |
| CTX-013 | The keypad has only a few keys, so each extra key press in a lookup is felt | all | assumed from the brief's keypad (OPEN-008) | assumed |

## Open questions

- OPEN-001: which value a wind high or low is taken on
- OPEN-005: PC, handheld or both
- OPEN-007: who uses it, and where
- OPEN-019: snow and ice in the rain gauge
