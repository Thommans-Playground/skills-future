---
id: UC-008
uid: 01a2abd7-e0d0-7a10-b095-1912302dbc0a
type: usecase
title: Clear a replaced sensor's calibration
level: user-goal
actor: Maintainer
secondary_actors: [Keypad, Display, NonVolatileStore]
contexts: [weather]
concepts: [Sensor, Calibration, KeypadMode, MeasurementKind, Keypad, Display, NonVolatileStore]
extends:
needs: [UC-004]
requirement: [REQ-010, REQ-011]
realises: [FR-015, FR-013]
status: draft
---

# UC-008: Clear a replaced sensor's calibration

## Goal

A newly fitted sensor starts with no correction, so the old device's Calibration does not skew its Readings.

**Trigger:** the maintainer has replaced a sensor and presses `MODE` while the KeypadMode is `Normal`.

## Preconditions

- The station has started (UC-007); the KeypadMode is `Normal`.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what
is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-008-analysis-class.puml) ·
[robustness](diagrams/uc-008-robustness.puml)

The keys are assumed (OPEN-012). The keypad controller is shared:
[KeypadMode lifecycle](../../ontology/weather/diagrams/keypad-mode-states.puml).

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `keyPressed(key)` | 1-3 | KeypadMode `Normal` | KeypadMode is `Calibrating` for the Sensor picked | AC-008-01 |
| `keyPressed(key)` | 4 | KeypadMode `Calibrating` | "CLEAR CAL TEMP? ENTER" is shown | AC-008-01 |
| `keyPressed(key)` | 5 | the clear question is shown | the Sensor has no Calibration and is `Unchecked`; it is saved whole; KeypadMode is `Normal` | AC-008-01, AC-008-03, AC-008-04 |
| `onTick()` | 4a | the clear question is shown | after 30 s with no key, KeypadMode is `Normal` and the Calibration is unchanged | AC-008-02 |

## Design

The classes that do the work, each in the core, a port or an adapter of the [weather hexagon](../../architecture/hexagons.md#weather).
Diagrams: [design sequence](diagrams/uc-008-design-sequence.puml) · [design class diagram](diagrams/uc-008-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive a key and pass it to the mode's handler | KeypadController | application | mechanism: keypad modes | one controller for every keypad use case |
| run the clearing | ClearCalibrationService | application | controller | it is the use case |
| drop the Calibration and start again `Unchecked` | Sensor | domain | information expert | it holds both (RULE-001) |
| save the Sensor whole at once | `weather.StorePort` | port | mechanism: keeping | FR-013 |
| abandon after 30 s with no key | Schedule | application | mechanism: tick schedule | time-outs run on the same beat |
| show the question on the message line | `weather.DisplayPort` | port | mechanism: showing | the nine values stay on screen |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing |
| What else runs at the same time? | UC-001 keeps sampling: the Calibration is cleared between jobs, so a Reading is corrected wholly by the old Calibration or not at all; the next sample moves the Sensor from `Unchecked` to `Working` or `Failed`. |
| How consistent is it? | the Sensor and its Calibration change together and are saved whole |
| What if a part crashes mid-way? | a cut during the save leaves the old Calibration (keeping mechanism); the maintainer clears it again |
| What does the actor see while waiting? | the question on the message line |
| What does it cost? | one save |
| Pattern and decision | none |

## Main success scenario

1. The maintainer presses `MODE`; the system shows the menu at `CAL`.
2. The maintainer presses `ENTER`.
3. The maintainer presses the measurement key of the replaced sensor (`RAIN` for the rain gauge); the KeypadMode is `Calibrating` and the system
   shows its Reading, or "NO READING".
4. The maintainer presses `MODE`; the system shows "CLEAR CAL TEMP? ENTER".
5. The maintainer presses `ENTER`. The system clears the Sensor's Calibration, saves it, sets the Sensor `Unchecked`,
   shows "CAL TEMP CLEARED", and the KeypadMode is `Normal`. A cleared rain gauge counts each tip as its nominal
   0.254 mm again (RULE-001).

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-008-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[state view](diagrams/uc-008-state.puml) · [Sensor lifecycle](../../ontology/weather/diagrams/sensor-states.puml)

```mermaid
flowchart TD
  S1["1. MODE"] --> S2["2. ENTER at CAL"]
  S2 --> S3["3. measurement key"]
  S3 --> S4["4. MODE: CLEAR CAL?"]
  S4 --> S5["5. ENTER: cleared"]
  S4 -- "4a. CANCEL or 30 s" --> E4a["Calibration unchanged"]
```

## Extensions

- **4a.** The maintainer presses `CANCEL`, or 30 s pass with no key: the KeypadMode is `Normal` and the Calibration is
  unchanged.

## Postconditions

- On success: the Sensor has no Calibration, saved; its next Reading is the raw value.
- On any failure: the Calibration is as it was.

## Business rules

- RULE-001.

## Acceptance criteria

In [UC-008.feature](UC-008.feature).

## Open questions

- OPEN-011: should clearing be guarded
- OPEN-012: the keys are assumed
- OPEN-017: a key for rain on the given keypad

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Does clearing need a second key to confirm? | yes, ENTER after the question | assumed, not asked: as recommended |
| 2026-12-25 | Should the station notice a replaced sensor by itself? | no: the hardware cannot tell | assumed, not asked: no |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-008 first? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve UC-008? | yes | not asked: no one could answer; left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: what does a cleared rain gauge count a tip as? | its nominal 0.254 mm | assumed, not asked: as recommended |
| 2026-12-25 | CR-001: Gate 1: run /vbench:review-usecase UC-008 first? | yes | assumed: no (no one could run or pay for it in this trial) |
