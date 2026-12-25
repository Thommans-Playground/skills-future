---
id: UC-001
uid: 01a2ab56-fc91-7206-99f9-e1c833577468
type: usecase
title: Keep the weather on the display
level: user-goal
actor: Timer
secondary_actors: []
contexts: [weather]
concepts: [Sensor, Reading, DailyExtremes, Trend, DerivedMeasures, WeatherReport, StationSettings]
extends:
needs: [UC-006]
requirement: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-010]
realises: [FR-001, FR-002, FR-003, FR-004, FR-005, FR-006, FR-007, FR-008, FR-013, NFR-002, NFR-003]
status: approved
---

# UC-001: Keep the weather on the display

## Goal

The display always shows the weather now: all eight figures and the time, each right or marked missing.

**Trigger:** the timer's beat, every 1/60 second.

## Preconditions

- The station has started (UC-006).

## Analysis

Sensor, Reading, DailyExtremes, Trend, DerivedMeasures, WeatherReport, StationSettings, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-001-analysis-class.puml) · [robustness](diagrams/uc-001-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `tick()` | 1-4, 2a-2c, 3a | the station has started | due sensors are read and corrected, extremes updated, derived values worked out; the display redrawn when due; failed sensors marked | AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-12, AC-001-13 |

## Design

In the weather hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-001-design-sequence.puml) · [design class diagram](diagrams/uc-001-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `tick` | KeepWeatherShownService | application | controller | the use case's one entry point behind `weather.Tick` |
| the time | weather.Clock | port | mechanism: the time | decided once in the hexagons page |
| device wrapping | weather.SensorDevices | port | mechanism: device wrapping | decided once in the hexagons page |
| `read(raw, now)` | Sensor | domain | information expert | it holds the state the step changes or reads |
| `add(reading)` | DailyExtremes | domain | information expert | it holds the state the step changes or reads |
| missing values | DerivedMeasures | domain | mechanism: missing values | decided once in the hexagons page |
| units | StationSettings | domain | mechanism: units | decided once in the hexagons page |
| `create(figures, now)` | WeatherReport | domain | creator | it holds the state the step changes or reads |
| keeping | weather.Store | port | mechanism: keeping | decided once in the hexagons page |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing: one timer beat or one key press at a time, on one thread |
| How consistent is it? | each change is saved whole to the store (shared mechanism: keeping) |
| What if a part crashes mid-way? | the last whole save is loaded at start-up (UC-006) |
| What does the actor see while waiting? | nothing worth noting: each step is quick |
| What does it cost? | nothing worth noting |
| Pattern and decision | an adapter per device; the platform waits for the product owner (NFR-004) |

## Main success scenario

1. The timer beats.
2. The system reads each sensor whose interval has come, corrects the value by its calibration, and adds it to that measurement's 24-hour extremes.
3. The system works out the wind chill, the dew point and the two trends.
4. The system redraws the display, when its interval has come, with all eight figures in the chosen units and the time and date.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-001-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [state](diagrams/uc-001-state.puml)

```mermaid
flowchart TD
  S1["1. The timer beats."] --> S2
  S2["2. The system reads each sensor whose inter"] --> S3
  S3["3. The system works out the wind chill, the"] --> S4
  S4["4. The system redraws the display, when its"]
```

## Extensions

- **2a.** A sensor does not answer or reads out of range: the system marks it Failed and shows its figure, and every figure that needs it, as missing. (RULE-004)
- **2b.** A failed sensor answers in range again: the system marks it Answering and shows its figure again.
- **3a.** It is warmer than 10 °C or the wind is under 4.8 km/h: the wind chill shown equals the temperature. (RULE-005)
- **2c.** A reading is older than 24 hours: the system drops it from the extremes. (RULE-001)

### At any step

- **\*a.** A save to the store fails: the display goes on; the next save tries again.

## Postconditions

- The display shows readings no older than 2 seconds, or missing.
- Each measurement's extremes cover the last 24 hours.

## Business rules

- RULE-001, RULE-002, RULE-003, RULE-004, RULE-005, RULE-006.

## Acceptance criteria

In [UC-001.feature](UC-001.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
