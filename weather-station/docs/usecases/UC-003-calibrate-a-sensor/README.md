---
id: UC-003
uid: 01a2ab56-fc96-712e-b615-30ca124fe80a
type: usecase
title: Calibrate a sensor
level: user-goal
actor: Weather watcher
secondary_actors: []
contexts: [weather]
concepts: [Sensor, Calibration, Reading]
extends:
needs: [UC-001]
requirement: [REQ-006]
realises: [FR-010, FR-014]
status: approved
---

# UC-003: Calibrate a sensor

## Goal

A sensor's readings match a known value from now on.

**Trigger:** the watcher compares a figure with a trusted instrument.

## Preconditions

- The sensor is Answering.

## Analysis

Sensor, Calibration, Reading, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-003-analysis-class.puml) · [robustness](diagrams/uc-003-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `calibrate(kind, trueValue)` | 1-4, 1a, 1b, 3a | the sensor is Answering | the sensor's calibration makes its current reading equal the true value; kept | AC-003-01, AC-003-02, AC-003-03, AC-003-04 |

## Design

In the weather hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-003-design-sequence.puml) · [design class diagram](diagrams/uc-003-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `calibrate` | CalibrateService | application | controller | the use case's one entry point behind `weather.Calibrate` |
| device wrapping | weather.SensorDevices | port | mechanism: device wrapping | decided once in the hexagons page |
| `calibrate(raw, trueValue, now)` | Sensor | domain | information expert | it holds the state the step changes or reads |
| the time | weather.Clock | port | mechanism: the time | decided once in the hexagons page |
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

1. The watcher chooses calibrate and a sensor.
2. The system shows the sensor's current reading.
3. The watcher enters the true value.
4. The system sets the sensor's calibration so the current reading equals the true value, keeps it, and shows the corrected reading.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-003-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [state](diagrams/uc-003-state.puml)

```mermaid
flowchart TD
  S1["1. The watcher chooses calibrate and a sens"] --> S2
  S2["2. The system shows the sensor's current re"] --> S3
  S3["3. The watcher enters the true value."] --> S4
  S4["4. The system sets the sensor's calibration"]
```

## Extensions

- **1a.** The sensor is Failed: the system says it cannot be calibrated now.
- **3a.** The true value is outside the sensor's range: the system refuses it. (RULE-006)
- **1b.** The sensor is the wind vane: the system asks for the true direction as one of 16 points. (RULE-002)

## Postconditions

- On success: every later reading of that sensor is corrected, also after a power loss.
- On any failure: the calibration is as it was.

## Business rules

- RULE-003.

## Acceptance criteria

In [UC-003.feature](UC-003.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
