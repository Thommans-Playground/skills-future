---
id: UC-004
uid: 01a2abd7-e0cc-75a4-9ee3-1653c3635908
type: usecase
title: Calibrate a sensor
level: user-goal
actor: Maintainer
secondary_actors: [Keypad, Display, NonVolatileStore]
contexts: [weather]
concepts: [Sensor, Calibration, Reading, MeasurementKind, KeypadMode, Keypad, Display, NonVolatileStore]
extends:
needs: [UC-001]
requirement: [REQ-004]
realises: [FR-009, FR-013]
status: approved
---

# UC-004: Calibrate a sensor

## Goal

A Sensor's later Readings match a known reference value: its Calibration is set from that value and kept through a
power cut.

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
| `keyPressed(key)` | 6 | KeypadMode `Calibrating`; the Sensor has a Reading | the Sensor's Calibration offset is the reference minus the raw value; it is saved whole; KeypadMode is `Normal` | AC-004-01, AC-004-02, AC-004-05, AC-004-06 |
| `onTick()` | 5a | KeypadMode `Calibrating` | after 30 s with no key, KeypadMode is `Normal` and the Calibration is unchanged | AC-004-04 |

## Design

The classes that do the work, each in the core, a port or an adapter of the [weather hexagon](../../architecture/hexagons.md#weather).
Diagrams: [design sequence](diagrams/uc-004-design-sequence.puml) · [design class diagram](diagrams/uc-004-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive a key and pass it to the mode's handler | KeypadController | application | mechanism: keypad modes | one controller for every keypad use case |
| run the calibration | CalibrateSensorService | application | controller | it is the use case |
| work out and replace the Calibration; refuse a reference outside the range | Sensor | domain | information expert | it holds the raw value, the Calibration and the range (RULE-001, RULE-008) |
| report a refusal word for word and stay in the mode | CalibrateSensorService | application | mechanism: refusals | "OUT OF RANGE", "NO READING" |
| save the Sensor whole at once | `weather.StorePort` | port | mechanism: keeping | FR-013 |
| abandon after 30 s with no key | Schedule | application | mechanism: tick schedule | time-outs run on the same beat |
| show prompts on the message line | `weather.DisplayPort` | port | mechanism: showing | the eight values stay on screen |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing: the new Calibration is put in place between two jobs |
| What else runs at the same time? | UC-001 keeps sampling this Sensor while the maintainer enters the value: the starting value follows the live Reading until the first `UP` or `DOWN`, then stays put. The new offset is put in place between jobs, so every Reading is corrected wholly by the old or wholly by the new Calibration, never half (AC-004-06). UC-002 keeps showing the eight values. |
| How consistent is it? | the Sensor and its Calibration change together and are saved whole |
| What if a part crashes mid-way? | before `ENTER` nothing has changed; a cut during the save leaves the old Calibration (keeping mechanism) |
| What does the actor see while waiting? | the value being entered, on the message line |
| What does it cost? | one save |
| Pattern and decision | none beyond the keypad modes mechanism |

## Main success scenario

1. The maintainer presses `MODE`.
2. The system shows "MODE: CAL" on the message line; `UP` and `DOWN` move through `CAL`, `CLOCK` and `UNITS`.
3. The maintainer presses `ENTER` at `CAL`, then the measurement key of the Sensor: `TEMP`, `PRES`, `HUM`, `WIND`
   for wind speed, or `WIND` twice for wind direction. The KeypadMode is `Calibrating`.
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
  S5 -- "5a. CANCEL or 30 s" --> E5a["nothing saved"]
  S6 -- "6a. out of range" --> E6a["OUT OF RANGE; stays"]
```

## Extensions

- **4a.** The Sensor is `Failed` or `Unchecked`: the system shows "CAL HUM NO READING"; `ENTER` does nothing; only
  `MODE` (clear, UC-008) and `CANCEL` work.
- **5a.** The maintainer presses `CANCEL`, or 30 s pass with no key: the KeypadMode is `Normal` and the Calibration is
  unchanged.
- **6a.** The reference value is outside the Sensor's possible range: the system shows "OUT OF RANGE", the value is
  kept for correcting, and the KeypadMode stays `Calibrating` (RULE-008).

### At any step

- **\*a.** The power goes before step 6 finishes saving: at the next start the old Calibration is in place.

## Postconditions

- On success: the Sensor's Calibration is the reference minus the raw value, saved; the next Reading is corrected by
  it.
- On any failure: the Sensor's Calibration is as it was before step 1.

## Business rules

- RULE-001, RULE-008.

## Acceptance criteria

In [UC-004.feature](UC-004.feature).

## Open questions

- OPEN-010: wind speed may need a factor, not only an offset
- OPEN-011: should calibrating be guarded
- OPEN-012: the keys and step sizes are assumed
- OPEN-013: the Sensors' possible ranges are assumed

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting value when calibrating? | the current corrected Reading | assumed, not asked: as recommended |
| 2026-12-25 | Sensor ranges for the criteria? | -40 to 60 °C, 870 to 1085 hPa, 0 to 100 %, 0 to 200 km/h | assumed, not asked: as recommended (OPEN-013) |
| 2026-12-25 | Can someone find or list Sensors by their Calibration? | no | assumed, not asked: no view needed |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-004 first? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve UC-004? | yes | not asked: no one could answer; left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
