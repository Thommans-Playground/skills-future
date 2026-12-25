---
id: UC-007
uid: 01a2ab56-fc98-71ba-810d-2e4d688037c4
type: usecase
title: Reset a replaced sensor
level: user-goal
actor: Maintainer
secondary_actors: []
contexts: [weather]
concepts: [Sensor, Calibration]
extends:
needs: [UC-006]
requirement: [REQ-009]
realises: [FR-016]
status: approved
---

# UC-007: Reset a replaced sensor

## Goal

A new sensor starts with no correction meant for the old one.

**Trigger:** the maintainer has swapped a sensor.

## Preconditions

- The maintainer has replaced the sensor.

## Analysis

Sensor, Calibration, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-007-analysis-class.puml) · [robustness](diagrams/uc-007-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `clearCalibration(kind)` | 1-4, 3a | the maintainer confirmed | the sensor has no calibration; kept | AC-007-01, AC-007-02 |

## Design

In the weather hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-007-design-sequence.puml) · [design class diagram](diagrams/uc-007-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `clearCalibration` | CalibrateService | application | controller | the use case's one entry point behind `weather.Calibrate` |
| `clearCalibration()` | Sensor | domain | information expert | it holds the state the step changes or reads |
| keeping | weather.Store | port | mechanism: keeping | decided once in the hexagons page |
| device wrapping | weather.Display | port | mechanism: device wrapping | decided once in the hexagons page |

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

1. The maintainer chooses reset calibration and the sensor.
2. The system asks to confirm.
3. The maintainer confirms.
4. The system clears the sensor's calibration, keeps that, and shows the raw reading.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-007-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. The maintainer chooses reset calibration"] --> S2
  S2["2. The system asks to confirm."] --> S3
  S3["3. The maintainer confirms."] --> S4
  S4["4. The system clears the sensor's calibrati"]
```

## Extensions

- **3a.** The maintainer does not confirm: nothing changes.

## Postconditions

- On success: the sensor has no calibration, also after a power loss.
- Otherwise: nothing changes.

## Business rules

- RULE-003.

## Acceptance criteria

In [UC-007.feature](UC-007.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
