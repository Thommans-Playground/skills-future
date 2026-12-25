---
id: UC-003
uid: 01a2abd7-e0cb-79c2-b280-af7e0d719233
type: usecase
title: Look up a 24-hour high or low
level: user-goal
actor: Weather watcher
secondary_actors: [Keypad, Display]
contexts: [weather]
concepts: [DailyExtremes, RainfallTotal, Extreme, MeasurementKind, KeypadMode, Units, StationSettings, Keypad, Display]
extends:
needs: [UC-001]
requirement: [REQ-003, REQ-011]
realises: [FR-008, FR-020, NFR-004]
status: draft
---

# UC-003: Look up a 24-hour high or low

## Goal

The watcher sees the highest or lowest value of one primary measurement, or the highest rain rate, over the previous
24 hours, and when it happened, in two key presses.

**Trigger:** the watcher presses `HIGH` or `LOW` while the KeypadMode is `Normal`.

## Preconditions

- The station has started (UC-007); the KeypadMode is `Normal`.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what
is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-003-analysis-class.puml) ·
[robustness](diagrams/uc-003-robustness.puml)

The keys are assumed (OPEN-012). The keypad controller and its modes are one, shared by UC-003 to UC-006 and UC-008:
[KeypadMode lifecycle](../../ontology/weather/diagrams/keypad-mode-states.puml). This use case's part of it is the
[state view](diagrams/uc-003-state.puml).

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `keyPressed(key)` | 1 | KeypadMode `Normal` | the message line says which extreme is being asked for; a measurement key is awaited for 5 s | AC-003-01, AC-003-05 |
| `keyPressed(key)` | 3 | a high or low was asked for within 5 s | the message line shows the Extreme and its time in the chosen Units, or for `HIGH` then `RAIN` the highest rain rate; KeypadMode is `ShowingExtreme` | AC-003-01, AC-003-02, AC-003-03, AC-003-09, AC-003-11 |
| `keyPressed(key)` | 5, 4c | KeypadMode `ShowingExtreme` | `CANCEL` clears the message line and KeypadMode is `Normal`; `HIGH` or `LOW` starts a new lookup | AC-003-06 |
| `onTick()` | 5, 3a | a lookup is waiting or shown | after 5 s with no measurement key, or 10 s showing, the message line is cleared and KeypadMode is `Normal` | AC-003-06, AC-003-07 |

## Design

The classes that do the work, each in the core, a port or an adapter of the [weather hexagon](../../architecture/hexagons.md#weather).
Diagrams: [design sequence](diagrams/uc-003-design-sequence.puml) · [design class diagram](diagrams/uc-003-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive a key and pass it to the mode's handler | KeypadController | application | mechanism: keypad modes | one controller, so a key means one thing at a time |
| ignore a key with no meaning now | KeypadMode | domain | mechanism: keypad modes | AC-003-04 |
| run the lookup | LookupExtremeService | application | controller | it is the use case |
| know the high or low and its time | DailyExtremes | domain | information expert | it holds the window (RULE-003) |
| know the highest rain rate and its time | RainfallTotal | domain | information expert | it holds the rain window (RULE-009) |
| show it in the chosen Units | Units | domain | mechanism: units at the edge | RULE-007 |
| write the message line without hiding the nine values | `weather.DisplayPort` | port | mechanism: showing | FR-018 |
| clear the line after 10 s, or the prompt after 5 s | Schedule | application | mechanism: tick schedule | time-outs run on the same beat |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing |
| What else runs at the same time? | UC-001 may make a new Extreme while one is shown: the line is rebuilt each second from DailyExtremes, so it shows the newer one (AC-003-08); the same holds for a new rainfall high from RainfallTotal. UC-002 redraws the nine values each second and never touches the message line. |
| How consistent is it? | the Extreme is read between jobs, never mid-sampling |
| What if a part crashes mid-way? | nothing is changed by a lookup; a restart returns to `Normal` |
| What does the actor see while waiting? | the prompt "HIGH: PICK" or "LOW: PICK" for up to 5 s |
| What does it cost? | nothing measurable |
| Pattern and decision | State pattern for KeypadMode (the keypad modes mechanism) |

## Main success scenario

1. The watcher presses `HIGH` (or `LOW`).
2. The system shows "HIGH: PICK" (or "LOW: PICK") on the message line.
3. The watcher presses `TEMP`, `PRES`, `HUM` or `WIND`, or after `HIGH` also `RAIN`.
4. The system shows the Extreme with its time on the message line, in the chosen Units, such as
   "TEMP HIGH 24.1 C 14:32"; the KeypadMode is `ShowingExtreme`. The nine values stay on the display.
5. After 10 s, or when the watcher presses `CANCEL`, the system clears the message line; the KeypadMode is `Normal`.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-003-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[state view](diagrams/uc-003-state.puml)

```mermaid
flowchart TD
  S1["1. HIGH or LOW"] --> S2["2. HIGH: PICK"]
  S2 --> S3["3. TEMP, PRES, HUM, WIND or RAIN"]
  S3 --> S4["4. Extreme with its time"]
  S4 --> S5["5. 10 s or CANCEL: cleared"]
  S3 -- "3a. no key in 5 s" --> E3a["prompt cleared"]
  S3 -- "3b. another key" --> E3b["ignored"]
  S4 -- "4a. WIND" --> E4a["speed and direction"]
  S4 -- "4b. no Readings in 24 h" --> E4b["NO DATA"]
  S4 -- "4c. HIGH or LOW again" --> S2
  S4 -- "4d. HIGH, RAIN" --> E4d["highest rain rate and its time"]
  S3 -- "3c. LOW, RAIN" --> E3c["ignored: no low of rainfall"]
```

## Extensions

- **3a.** No measurement key within 5 s: the prompt is cleared; the KeypadMode stays `Normal`.
- **3b.** Any other key: it is ignored; the prompt stays.
- **3c.** `RAIN` after `LOW`: rainfall has no low, so it is ignored like any other key; the prompt stays.
- **4a.** `WIND` was pressed: the line shows speed and the direction at that moment, "WIND HIGH 52 KMH NW 03:15".
- **4b.** No Reading of that primary in the last 24 hours (it has been `Failed`, or the station just started): the line
  shows "TEMP HIGH NO DATA".
- **4c.** While an Extreme is shown, the watcher presses `HIGH` or `LOW`: a new lookup starts at step 2.
- **4d.** `RAIN` was pressed after `HIGH`: the line shows the highest rain rate in the last 24 hours and when it was
  reached, "RAIN HIGH 6.4 MM/H 03:59" (RULE-009). With no rain in the last 24 hours it shows "RAIN HIGH 0.0 MM/H";
  with the gauge `Failed` the whole time, "RAIN HIGH NO DATA".

### At any step

- **\*a.** A new Extreme arrives while one is shown: the line shows the new one at the next second.

## Postconditions

- On success: the watcher has seen the value and its time; nothing is changed.
- On any failure: nothing is changed; the KeypadMode is `Normal`.

## Business rules

- RULE-003, RULE-007, RULE-009.

## Acceptance criteria

In [UC-003.feature](UC-003.feature).

## Open questions

- OPEN-001: which value a wind high or low is taken on
- OPEN-012: the keys and the time-outs are assumed
- OPEN-015: what the rainfall high is
- OPEN-017: a key for rain on the given keypad

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Keys for a lookup? | HIGH or LOW, then the measurement key | assumed, not asked: as recommended (OPEN-012) |
| 2026-12-25 | How long is an extreme shown? | 10 s, or until CANCEL | assumed, not asked: as recommended |
| 2026-12-25 | Can the watcher list or filter by anything they set here? | nothing is set here | assumed, not asked: no view needed |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-003 first? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve UC-003? | yes | not asked: no one could answer; left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: what does LOW then RAIN do? | nothing: ignored, rainfall has no low | assumed, not asked: as recommended |
| 2026-12-25 | CR-001: what does the rainfall high show with no rain? | "RAIN HIGH 0.0 MM/H", no time | assumed, not asked: as recommended |
| 2026-12-25 | CR-001: Gate 1: run /vbench:review-usecase UC-003 first? | yes | assumed: no (no one could run or pay for it in this trial) |
