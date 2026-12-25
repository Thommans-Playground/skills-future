---
id: UC-002
uid: 01a2abd7-e0c9-7f0e-988f-da066dff650b
type: usecase
title: Show the weather
level: system-step
actor: none
secondary_actors: [Clock, Display]
contexts: [weather]
concepts: [Reading, MeasurementKind, RainfallTotal, WeatherCalculator, Trend, WeatherReport, StationSettings, Units, Clock, Display]
extends: UC-001
needs: [UC-001]
requirement: [REQ-001, REQ-002, REQ-011]
realises: [FR-002, FR-003, FR-004, FR-005, FR-012, FR-017, FR-018, NFR-001, NFR-003]
status: draft
---

# UC-002: Show the weather

## Goal

All nine measurements, the rainfall included, and the time and date are on the Display, each under 2 s old, the derived ones worked out.

**Trigger:** once a second, on the tick after UC-001's sampling job.

## Preconditions

- The station has started (UC-007).

## Analysis

The words this use case needs, and how they relate, then what is touched, what coordinates the flow and what is kept
(`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-002-analysis-class.puml) ·
[robustness](diagrams/uc-002-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `onTick()` | 1 | a second has passed since the last report | wind chill, dew point and both Trends are worked out from the latest Readings, or missing; a WeatherReport holds the nine values, the rainfall over the previous 24 hours from RainfallTotal among them, in the chosen Units and the time; the Display shows it | AC-002-01 to AC-002-10 |

## Design

The classes that do the work, each in the core, a port or an adapter of the [weather hexagon](../../architecture/hexagons.md#weather).
Diagrams: [design sequence](diagrams/uc-002-design-sequence.puml) · [design class diagram](diagrams/uc-002-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| run the report job once a second | Schedule | application | mechanism: tick schedule | the same beat as sampling, after it |
| build and show the report | ReportService | application | controller | it is the use case |
| know the time and date | `weather.ClockPort` | port | mechanism: the time | one source for every time shown |
| work out wind chill, dew point and the Trends | WeatherCalculator | domain | information expert | it holds the formulas (RULE-004, RULE-005, RULE-006) |
| give a missing result for a missing input | WeatherCalculator | domain | mechanism: missing values | RULE-002 |
| put the values in the chosen Units | Units | domain | mechanism: units at the edge | RULE-007 |
| know the rainfall over the previous 24 hours | RainfallTotal | domain | information expert | it holds the rain window (RULE-009) |
| hold the nine values and the time | WeatherReport | domain | creator | ReportService makes it from what it closely uses |
| draw only what changed | `weather.DisplayPort` | port | mechanism: showing | keeps each tick's work short (NFR-002) |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing |
| What else runs at the same time? | UC-001 samples on the same tick, before this job, so the report never mixes Readings from two half-done samplings. UC-003 to UC-006 and UC-008 write only the message line; this job never touches it. UC-006 changes the Units between jobs, so a report is wholly in the old or the new Units. UC-004 calibrating the rain gauge adds nothing to RainfallTotal, so the rainfall shown does not jump while water is poured (RULE-010). |
| How consistent is it? | the report is built from one tick's Readings and one time |
| What if a part crashes mid-way? | nothing is kept; the next second builds a new report |
| What does the actor see while waiting? | the last report, at most a second old |
| What does it cost? | four small sums and one partial redraw a second |
| Pattern and decision | none |

## Main success scenario

1. Once a second, on a tick, the system takes the time and date from the Clock.
2. The system works out the wind chill from the latest temperature and wind speed.
3. The system works out the dew point from the latest temperature and humidity.
4. The system works out the temperature Trend and the pressure Trend, comparing now with 3 hours ago.
5. The system builds the WeatherReport: the eight values and the rainfall over the previous 24 hours from
   RainfallTotal, in the chosen Units, and the time and date.
6. The system shows the WeatherReport on the Display, redrawing only what changed, and leaves the message line alone.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-002-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. Take the time"] --> S2["2. Wind chill"]
  S2 --> S3["3. Dew point"]
  S3 --> S4["4. Trends"]
  S4 --> S5["5. Build the report in Units"]
  S5 --> S6["6. Show it"]
  S2 -- "2a. warm or calm" --> E2a["wind chill = temperature"]
  S2 -- "2b. an input missing" --> E2b["shown as ---"]
  S4 -- "4a. under 3 hours of history" --> E4a["Trend shown as --"]
  S5 -- "5a. rain gauge Failed" --> E5a["rainfall shown as ---"]
```

## Extensions

- **2a.** The temperature is above 10 °C, or the wind is 4.8 km/h or less: the wind chill equals the temperature
  (RULE-004).
- **2b.** A Reading a derived value needs is missing: that derived value is shown as missing, `---` (RULE-002). The
  same holds for dew point (step 3) and the Trends (step 4); a missing primary is shown as `---` too.
- **5a.** The rain gauge is `Failed`: the rainfall is shown as missing, `---`, since rain may be falling unseen
  (RULE-002); nothing derived needs it.
- **4a.** There are under 3 hours of Readings since start-up: the Trend is shown as not yet known, `--` (RULE-006).

## Postconditions

- On success: the Display shows the nine values and the time and date, each under 2 s old.
- On any failure: the Display keeps the previous report; nothing is kept.

## Business rules

- RULE-002, RULE-004, RULE-005, RULE-006, RULE-007, RULE-009.

## Acceptance criteria

In [UC-002.feature](UC-002.feature).

## Open questions

- OPEN-003: the trend threshold (the values in AC-002-05 are assumed)
- OPEN-008: the suggested targets in NFR-001 and NFR-003
- OPEN-014: which rainfall is shown
- OPEN-016: rainfall units on their own switch or not

## Asked

No state changes here: this use case has no state diagram.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | How is a missing value shown? | `---`, and `--` for a Trend not yet known | assumed, not asked: as recommended |
| 2026-12-25 | Trend threshold for the criteria? | 1 °C and 1 hPa over 3 hours | assumed, not asked: as recommended (OPEN-003) |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-002 first? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve UC-002? | yes | not asked: no one could answer; left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: what is shown for rainfall when the gauge has failed? | `---` | assumed, not asked: as recommended |
| 2026-12-25 | CR-001: to how many places is rainfall shown? | 0.1 mm, 0.01 in | assumed, not asked: as recommended |
| 2026-12-25 | CR-001: Gate 1: run /vbench:review-usecase UC-002 first? | yes | assumed: no (no one could run or pay for it in this trial) |
