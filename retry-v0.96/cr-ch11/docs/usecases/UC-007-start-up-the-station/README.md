---
id: UC-007
uid: 01a2abd7-e0d0-7b67-accf-f0c5f0f73331
type: usecase
title: Start up the station
level: system-step
actor: none
secondary_actors: [NonVolatileStore, SensorHardware, Clock, Display, Timer]
contexts: [weather]
concepts: [Sensor, Calibration, DailyExtremes, RainfallTotal, StationSettings, KeypadMode, NonVolatileStore, SensorHardware, Clock, Display, Timer]
extends:
needs: [UC-001]
requirement: [REQ-008, REQ-009, REQ-011]
realises: [FR-013, FR-014, FR-017, FR-021]
status: draft
---

# UC-007: Start up the station

## Goal

After power-on the station carries on where it was: calibrations, units, the 24-hour extremes and the 24-hour rainfall are back, each
Sensor has been checked, and a dead one is shown.

**Trigger:** the power comes on.

## Preconditions

- None: this is where the station begins.

## Analysis

The words this use case needs, and how they relate, then what is touched, what coordinates the flow and what is kept
(`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-007-analysis-class.puml) ·
[robustness](diagrams/uc-007-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `start()` | 1-5 | power has just come on | each Sensor has its saved Calibration, or none; DailyExtremes, RainfallTotal and StationSettings are loaded, or empty and metric; Readings and rain older than 24 hours are gone; each Sensor is `Working` or `Failed`; the report is shown; KeypadMode is `Normal`; the tick schedule runs | AC-007-01 to AC-007-07 |

## Design

The classes that do the work, each in the core, a port or an adapter of the [weather hexagon](../../architecture/hexagons.md#weather).
Diagrams: [design sequence](diagrams/uc-007-design-sequence.puml) · [design class diagram](diagrams/uc-007-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive power-on and run the start-up | StartupService | application | controller | it is the use case |
| load each record whole, or start it empty | `weather.StorePort` | port | mechanism: keeping | FR-013, FR-021 |
| drop Readings older than 24 hours | DailyExtremes | domain | information expert | it holds the window (RULE-003) |
| drop rain older than 24 hours | RainfallTotal | domain | information expert | it holds the rain window (RULE-009) |
| read each device once | `weather.SensorPort` | port | mechanism: device reading | the same read as sampling |
| check the value and set the Sensor's state | Sensor | domain | mechanism: correction and range | RULE-002 |
| know the time | `weather.ClockPort` | port | mechanism: the time | for the window and the report |
| show the report and name a failed Sensor | `weather.DisplayPort` | port | mechanism: showing | FR-014 |
| set the KeypadMode to `Normal` and start the beat | Schedule | application | mechanism: tick schedule | nothing else runs until start-up ends |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing: the tick schedule starts only at step 5 |
| What else runs at the same time? | nothing: keys pressed before step 5 are dropped, and UC-001 and UC-002 start at step 5 |
| How consistent is it? | each record is loaded whole or not at all |
| What if a part crashes mid-way? | the next power-on starts again from step 1; nothing is written during start-up |
| What does the actor see while waiting? | "STARTING" on the message line, for under 2 s |
| What does it cost? | four loads and six reads |
| Pattern and decision | none |

## Main success scenario

1. The power comes on. The system shows "STARTING" and loads each Sensor's Calibration, DailyExtremes,
   RainfallTotal and StationSettings from the NonVolatileStore; every Sensor is `Unchecked`.
2. The system drops from DailyExtremes every Reading, and from RainfallTotal all rain, older than 24 hours by the
   Clock.
3. The system reads each SensorHardware once; each that answers in range becomes `Working`.
4. The system shows the WeatherReport, with "START OK" on the message line.
5. The KeypadMode is `Normal` and the tick schedule starts, so UC-001 and UC-002 take over.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-007-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[state view](diagrams/uc-007-state.puml) · [Sensor lifecycle](../../ontology/weather/diagrams/sensor-states.puml)

```mermaid
flowchart TD
  S1["1. Load saved records"] --> S2["2. Drop Readings and rain over 24 h old"]
  S2 --> S3["3. Read each Sensor once"]
  S3 --> S4["4. Show the report, START OK"]
  S4 --> S5["5. Normal; the beat starts"]
  S1 -- "1a. nothing saved, or unreadable" --> E1a["start empty, metric"]
  S3 -- "3a. a Sensor does not answer" --> E3a["Failed; CHECK HUM"]
```

## Extensions

- **1a.** A record was never saved (first start) or cannot be read: that record starts empty: no Calibration, empty
  DailyExtremes, empty RainfallTotal, metric Units. When a record could not be read, the message line shows "STORE RESET" for 10 s.
- **3a.** A Sensor does not answer, or answers out of range: it is `Failed`, its value is shown as `---`, and the
  message line names it, "CHECK HUM", instead of "START OK". Several are named in turn. For the rain gauge only its
  counter can be checked, "CHECK RAIN": a blocked funnel passes (OPEN-018).

## Postconditions

- On success: the station runs, with what was saved before the power went.
- On any failure: the station still runs; what could not be loaded starts empty and is said so.

## Business rules

- RULE-002, RULE-003, RULE-009.

## Acceptance criteria

In [UC-007.feature](UC-007.feature).

## Open questions

- OPEN-004: what to keep through a power loss was assumed
- OPEN-018: a blocked rain gauge passes the start-up check

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | What if a saved record cannot be read? | start it empty and say so | assumed, not asked: "STORE RESET" for 10 s |
| 2026-12-25 | Who starts and stops the station? | the power; no one else | assumed, not asked: as recommended (CTX-011) |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-007 first? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve UC-007? | yes | not asked: no one could answer; left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: what does the start-up check prove for the rain gauge? | only that its counter answers | assumed, not asked: as recommended (OPEN-018) |
| 2026-12-25 | CR-001: Gate 1: run /vbench:review-usecase UC-007 first? | yes | assumed: no (no one could run or pay for it in this trial) |
