---
id: UC-006
uid: 01a2ab56-fc98-7268-96d1-49816b763894
type: usecase
title: Start the station
level: user-goal
actor: Maintainer
secondary_actors: []
contexts: [weather]
concepts: [Sensor, Calibration, DailyExtremes, StationSettings]
extends:
needs: []
requirement: [REQ-009, REQ-010]
realises: [FR-015, FR-014]
status: approved
---

# UC-006: Start the station

## Goal

The station comes up knowing which devices work, with what it kept before.

**Trigger:** power on, after installing or after a power loss.

## Preconditions

- The devices are connected.

## Analysis

Sensor, Calibration, DailyExtremes, StationSettings, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-006-analysis-class.puml) · [robustness](diagrams/uc-006-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `start()` | 1-4, 2a, 3a | none | kept data loaded or defaults; each sensor Answering or Failed; any failure shown | AC-006-01, AC-006-02, AC-006-03, AC-006-04 |

## Design

In the weather hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-006-design-sequence.puml) · [design class diagram](diagrams/uc-006-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `start` | StartStationService | application | controller | the use case's one entry point behind `weather.Start` |
| keeping | weather.Store | port | mechanism: keeping | decided once in the hexagons page |
| device wrapping | weather.SensorDevices | port | mechanism: device wrapping | decided once in the hexagons page |
| `checked(answers)` | Sensor | domain | information expert | it holds the state the step changes or reads |
| the time | weather.Clock | port | mechanism: the time | decided once in the hexagons page |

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

1. The maintainer powers the station on.
2. The system loads the kept calibrations, settings and the day's readings.
3. The system checks each sensor and device and marks each sensor Answering or Failed.
4. The system shows which devices do not answer, if any, then the usual display.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-006-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [state](diagrams/uc-006-state.puml)

```mermaid
flowchart TD
  S1["1. The maintainer powers the station on."] --> S2
  S2["2. The system loads the kept calibrations, "] --> S3
  S3["3. The system checks each sensor and device"] --> S4
  S4["4. The system shows which devices do not an"]
```

## Extensions

- **2a.** Nothing was kept, or it cannot be read: the system starts with no calibrations, default units and no history, and says so.
- **3a.** The clock does not answer: the system says so and asks for the time (UC-004).

## Postconditions

- Every sensor is Answering or Failed; kept data is loaded.

## Business rules

- none.

## Acceptance criteria

In [UC-006.feature](UC-006.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
