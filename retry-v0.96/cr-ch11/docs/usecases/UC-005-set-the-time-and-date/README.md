---
id: UC-005
uid: 01a2abd7-e0cd-75f4-87e2-724ce4d8ff7b
type: usecase
title: Set the time and date
level: user-goal
actor: Maintainer
secondary_actors: [Keypad, Display, Clock]
contexts: [weather]
concepts: [KeypadMode, DailyExtremes, RainfallTotal, Clock, Keypad, Display]
extends:
needs: [UC-002]
requirement: [REQ-004, REQ-002, REQ-011]
realises: [FR-010, FR-005, FR-006, FR-017]
status: draft
---

# UC-005: Set the time and date

## Goal

The Clock holds the right time and date, so every Reading, Extreme and the display carry the right time.

**Trigger:** the maintainer presses `MODE` while the KeypadMode is `Normal`.

## Preconditions

- The station has started (UC-007); the KeypadMode is `Normal`.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what
is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-005-analysis-class.puml) ·
[robustness](diagrams/uc-005-robustness.puml)

The keys are assumed (OPEN-012). The keypad controller is shared:
[KeypadMode lifecycle](../../ontology/weather/diagrams/keypad-mode-states.puml).

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `keyPressed(key)` | 1, 2 | KeypadMode `Normal` | KeypadMode is `SettingClock`; the current date and time are shown with the year flashing | AC-005-01 |
| `keyPressed(key)` | 3, 4 | KeypadMode `SettingClock` | the flashing field moved one up or down, or the next field flashes | AC-005-01 |
| `keyPressed(key)` | 5 | KeypadMode `SettingClock`, at the minute field | the Clock holds the date and time entered, seconds 00; DailyExtremes holds only Readings, and RainfallTotal only rain, of the 24 hours before the new time; KeypadMode is `Normal` | AC-005-01, AC-005-02, AC-005-04, AC-005-05 |
| `onTick()` | 3a | KeypadMode `SettingClock` | after 30 s with no key, KeypadMode is `Normal` and the Clock is unchanged | AC-005-03 |

## Design

The classes that do the work, each in the core, a port or an adapter of the [weather hexagon](../../architecture/hexagons.md#weather).
Diagrams: [design sequence](diagrams/uc-005-design-sequence.puml) · [design class diagram](diagrams/uc-005-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive a key and pass it to the mode's handler | KeypadController | application | mechanism: keypad modes | one controller for every keypad use case |
| run the clock setting | SetClockService | application | controller | it is the use case |
| check the date is real; refuse it word for word | SetClockService | application | mechanism: refusals | "INVALID DATE" |
| set the Clock | `weather.ClockPort` | port | mechanism: the time | the one place time comes from |
| re-cut the window against the new time | DailyExtremes | domain | information expert | it holds the window (RULE-003) |
| re-cut the rain window against the new time | RainfallTotal | domain | information expert | it holds the rain window (RULE-009) |
| abandon after 30 s with no key | Schedule | application | mechanism: tick schedule | time-outs run on the same beat |
| show the fields on the message line | `weather.DisplayPort` | port | mechanism: showing | the nine values stay on screen |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing |
| What else runs at the same time? | UC-001 keeps sampling with the old time until `ENTER`; the Clock is set between jobs, so a tick uses wholly the old or wholly the new time. UC-002 shows the old time until the next second. |
| How consistent is it? | the Clock and both windows are changed in one job |
| What if a part crashes mid-way? | before `ENTER` nothing has changed; the hardware Clock keeps its own time through a power cut (CTX-006) |
| What does the actor see while waiting? | the fields on the message line, one flashing |
| What does it cost? | nothing measurable |
| Pattern and decision | none |

## Main success scenario

1. The maintainer presses `MODE`; the system shows the menu.
2. The maintainer moves to `CLOCK` with `UP` or `DOWN` and presses `ENTER`. The KeypadMode is `SettingClock`; the
   system shows "SET 2026-12-25 14:32" with the year flashing.
3. The maintainer sets the flashing field with `UP` and `DOWN`, and presses `ENTER` to go to the next field.
4. Step 3 repeats for month, day, hour and minute.
5. At `ENTER` on the minute field, the system checks the date is real, sets the Clock with the seconds at 00, keeps in
   DailyExtremes only the Readings, and in RainfallTotal only the rain, of the 24 hours before the new time, shows "CLOCK SET", and the KeypadMode is
   `Normal`.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-005-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[state view](diagrams/uc-005-state.puml)

```mermaid
flowchart TD
  S1["1. MODE"] --> S2["2. CLOCK, ENTER"]
  S2 --> S3["3. UP / DOWN, ENTER"]
  S3 --> S4["4. each field"]
  S4 --> S5["5. ENTER: CLOCK SET"]
  S3 -- "3a. CANCEL or 30 s" --> E3a["Clock unchanged"]
  S5 -- "5a. impossible date" --> E5a["INVALID DATE; day flashes"]
```

## Extensions

- **3a.** The maintainer presses `CANCEL`, or 30 s pass with no key: the KeypadMode is `Normal` and the Clock is
  unchanged.
- **5a.** The date does not exist, such as 31 April or 29 February in a year that is not a leap year: the system
  shows "INVALID DATE", the day field flashes, and the KeypadMode stays `SettingClock`.

## Postconditions

- On success: the Clock holds the new time; the display shows it within a second; DailyExtremes and RainfallTotal
  cover the 24 hours before it.
- On any failure: the Clock, DailyExtremes and RainfallTotal are as they were.

## Business rules

- RULE-003, RULE-009.

## Acceptance criteria

In [UC-005.feature](UC-005.feature).

## Open questions

- OPEN-011: should setting the clock be guarded
- OPEN-012: the keys are assumed

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | When the clock moves, what happens to the window? | keep only Readings of the 24 hours before the new time | assumed, not asked: as recommended; setting it back drops Readings stamped after the new time |
| 2026-12-25 | Seconds when the clock is set? | 00 | assumed, not asked: 00 |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-005 first? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve UC-005? | yes | not asked: no one could answer; left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: when the clock moves, what happens to the rain window? | the same as DailyExtremes: keep only rain of the 24 hours before the new time | assumed, not asked: as recommended |
| 2026-12-25 | CR-001: Gate 1: run /vbench:review-usecase UC-005 first? | yes | assumed: no (no one could run or pay for it in this trial) |
