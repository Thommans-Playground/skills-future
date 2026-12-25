---
id: UC-004
uid: 01a2abd7-e0cc-75a4-9ee3-1653c3635908
type: usecase
title: Calibrate a sensor
level: user-goal
actor: Maintainer
secondary_actors: [Keypad, Display, NonVolatileStore, SensorHardware]
contexts: [weather]
concepts: [Sensor, Calibration, Reading, MeasurementKind, RainfallTotal, KeypadMode, Keypad, Display, NonVolatileStore]
extends:
needs: [UC-001]
requirement: [REQ-004, REQ-011]
realises: [FR-009, FR-013]
status: draft
---

# UC-004: Calibrate a sensor

## Goal

A Sensor's later Readings match a known reference value: its Calibration is set from that value and kept through a
power cut. For the rain gauge the reference is a known amount of water poured through it.

**Trigger:** the maintainer presses `MODE` while the KeypadMode is `Normal`, holding a reference instrument.

## Preconditions

- The station has started (UC-007); the KeypadMode is `Normal`.
- The maintainer knows the true value now, from a reference instrument.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what
is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-004-analysis-class.puml) ·
[robustness](diagrams/uc-004-robustness.puml)

The keys and the step sizes are assumed (OPEN-012); anyone at the keypad can do this (OPEN-011). The keypad
controller is shared: [KeypadMode lifecycle](../../ontology/weather/diagrams/keypad-mode-states.puml).

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `keyPressed(key)` | 1, 2 | KeypadMode `Normal` | the menu is on the message line, `CAL` first | AC-004-01 |
| `keyPressed(key)` | 3 | the menu is shown at `CAL` | KeypadMode is `Calibrating` for the Sensor picked; its corrected Reading is shown as the starting value, or "NO READING" | AC-004-01, AC-004-03 |
| `keyPressed(key)` | 5 | KeypadMode `Calibrating` | the value shown moved one step up or down | AC-004-01 |
| `keyPressed(key)` | 6 | KeypadMode `Calibrating`; the Sensor has a Reading | the Sensor's Calibration offset is the reference minus the raw value, or for the rain gauge the factor is the known amount over the nominal amount of the tips counted; it is saved whole; KeypadMode is `Normal` | AC-004-01, AC-004-02, AC-004-05, AC-004-06, AC-004-08, AC-004-09, AC-004-10 |
| `onTick()` | 4b | KeypadMode `Calibrating` the rain gauge | the tip is counted for the calibration, not as rain; the amount shown rises by 0.254 mm; the time-out starts again | AC-004-08, AC-004-11 |
| `onTick()` | 5a | KeypadMode `Calibrating` | after 30 s with no key, KeypadMode is `Normal` and the Calibration is unchanged | AC-004-04 |

## Design

The classes that do the work, each in the core, a port or an adapter of the [weather hexagon](../../architecture/hexagons.md#weather).
Diagrams: [design sequence](diagrams/uc-004-design-sequence.puml) · [design class diagram](diagrams/uc-004-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive a key and pass it to the mode's handler | KeypadController | application | mechanism: keypad modes | one controller for every keypad use case |
| run the calibration | CalibrateSensorService | application | controller | it is the use case |
| work out and replace the Calibration; refuse a reference outside the range, or a rain gauge factor with no tips or outside its limits | Sensor | domain | information expert | it holds the raw value, the Calibration and the range (RULE-001, RULE-008) |
| count the rain gauge's tips while it is calibrated, and keep them out of RainfallTotal | CalibrateSensorService | application | controller | sampling hands it the tips in this mode (RULE-010) |
| report a refusal word for word and stay in the mode | CalibrateSensorService | application | mechanism: refusals | "OUT OF RANGE", "NO READING", "CAL RAIN NO TIPS" |
| save the Sensor whole at once | `weather.StorePort` | port | mechanism: keeping | FR-013 |
| abandon after 30 s with no key, or for the rain gauge with no key and no tip | Schedule | application | mechanism: tick schedule | time-outs run on the same beat |
| show prompts on the message line | `weather.DisplayPort` | port | mechanism: showing | the nine values stay on screen |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing: the new Calibration is put in place between two jobs |
| What else runs at the same time? | UC-001 keeps sampling this Sensor while the maintainer enters the value: the starting value follows the live Reading until the first `UP` or `DOWN`, then stays put. The new offset is put in place between jobs, so every Reading is corrected wholly by the old or wholly by the new Calibration, never half (AC-004-06). While the rain gauge is calibrated, UC-001's sampling counts its tips for the calibration and adds none to RainfallTotal (RULE-010, AC-001-19), so the poured water never shows as rain. UC-002 keeps showing the nine values. |
| How consistent is it? | the Sensor and its Calibration change together and are saved whole |
| What if a part crashes mid-way? | before `ENTER` nothing has changed; a cut during the save leaves the old Calibration (keeping mechanism) |
| What does the actor see while waiting? | the value being entered, on the message line |
| What does it cost? | one save |
| Pattern and decision | none beyond the keypad modes mechanism |

## Main success scenario

1. The maintainer presses `MODE`.
2. The system shows "MODE: CAL" on the message line; `UP` and `DOWN` move through `CAL`, `CLOCK` and `UNITS`.
3. The maintainer presses `ENTER` at `CAL`, then the measurement key of the Sensor: `TEMP`, `PRES`, `HUM`, `WIND`
   for wind speed, `WIND` twice for wind direction, or `RAIN` for the rain gauge. The KeypadMode is `Calibrating`.
4. The system shows the Sensor's current corrected Reading as the starting value, such as "CAL TEMP 21.4".
5. The maintainer moves the value with `UP` and `DOWN` to the reference value: 0.1 °C, 0.1 hPa, 1 %, 1 km/h or one
   of the 16 compass points a press.
6. The maintainer presses `ENTER`. The system sets the Sensor's Calibration offset to the reference minus the raw
   value, saves it, shows "CAL TEMP DONE", and the KeypadMode is `Normal`. Every Reading from then on is corrected by
   it.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-004-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[state view](diagrams/uc-004-state.puml) · [Sensor lifecycle](../../ontology/weather/diagrams/sensor-states.puml)

```mermaid
flowchart TD
  S1["1. MODE"] --> S2["2. Menu: CAL"]
  S2 --> S3["3. ENTER, measurement key"]
  S3 --> S4["4. Current Reading shown"]
  S4 --> S5["5. UP / DOWN to the reference"]
  S5 --> S6["6. ENTER: saved, DONE"]
  S4 -- "4a. no Reading" --> E4a["NO READING; ENTER does nothing"]
  S4 -- "4b. RAIN" --> E4b["count tips as water is poured; set the known amount; factor"]
  S6 -- "6b. rain gauge, no tip counted" --> E6b["CAL RAIN NO TIPS; stays"]
  S5 -- "5a. CANCEL or 30 s" --> E5a["nothing saved"]
  S6 -- "6a. out of range" --> E6a["OUT OF RANGE; stays"]
```

## Extensions

- **4a.** The Sensor is `Failed` or `Unchecked`: the system shows "CAL HUM NO READING"; `ENTER` does nothing; only
  `MODE` (clear, UC-008) and `CANCEL` work.
- **4b.** The Sensor is the rain gauge: the system counts its tips from now on, as calibration and never as rain
  (RULE-010), and shows the nominal amount counted, "CAL RAIN 0.0 MM". The maintainer pours the known amount of water
  slowly through the funnel; the amount shown rises by 0.254 mm a tip, and the 30 s time-out counts from the last tip or
  key. Once the water has drained, the maintainer moves the value with `UP` and `DOWN`, 0.1 mm or 0.01 in a press, to
  the known amount and presses `ENTER`. The system sets the gauge's Calibration factor to the known amount over the
  nominal amount counted, saves it, shows "CAL RAIN DONE", and the KeypadMode is `Normal`. Every tip from then on is
  corrected by it (RULE-001).
- **5a.** The maintainer presses `CANCEL`, or 30 s pass with no key: the KeypadMode is `Normal` and the Calibration is
  unchanged.
- **6a.** The reference value is outside the Sensor's possible range: the system shows "OUT OF RANGE", the value is
  kept for correcting, and the KeypadMode stays `Calibrating` (RULE-008). For the rain gauge, the same happens when the
  factor would be outside 0.8 to 1.2.
- **6b.** The rain gauge counted no tip: the system shows "CAL RAIN NO TIPS", the Calibration is unchanged, and the
  KeypadMode stays `Calibrating` (RULE-008).

### At any step

- **\*a.** The power goes before step 6 finishes saving: at the next start the old Calibration is in place.

## Postconditions

- On success: the Sensor's Calibration is the reference minus the raw value, or the rain gauge's factor, saved; the
  next Reading is corrected by it; no poured water was counted as rain.
- On any failure: the Sensor's Calibration is as it was before step 1.

## Business rules

- RULE-001, RULE-008, RULE-010.

## Acceptance criteria

In [UC-004.feature](UC-004.feature).

## Open questions

- OPEN-010: wind speed may need a factor, not only an offset
- OPEN-011: should calibrating be guarded
- OPEN-012: the keys and step sizes are assumed
- OPEN-013: the Sensors' possible ranges are assumed
- OPEN-017: a key for rain on the given keypad
- OPEN-021: the rain gauge factor limits and time-out are assumed

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting value when calibrating? | the current corrected Reading | assumed, not asked: as recommended |
| 2026-12-25 | Sensor ranges for the criteria? | -40 to 60 °C, 870 to 1085 hPa, 0 to 100 %, 0 to 200 km/h | assumed, not asked: as recommended (OPEN-013) |
| 2026-12-25 | Can someone find or list Sensors by their Calibration? | no | assumed, not asked: no view needed |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-004 first? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve UC-004? | yes | not asked: no one could answer; left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: how is the rain gauge calibrated? | pour a known amount, count the tips, set the amount; factor = known over nominal | assumed, not asked: as recommended |
| 2026-12-25 | CR-001: when does a rain gauge calibration time out? | 30 s after the last tip or key | assumed, not asked: as recommended (OPEN-021) |
| 2026-12-25 | CR-001: how far may the factor move? | 0.8 to 1.2 | assumed, not asked: as recommended (OPEN-021) |
| 2026-12-25 | CR-001: Gate 1: run /vbench:review-usecase UC-004 first? | yes | assumed: no (no one could run or pay for it in this trial) |
