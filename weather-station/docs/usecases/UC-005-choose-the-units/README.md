---
id: UC-005
uid: 01a2ab56-fc97-73a2-b9e5-c2fcf2b2f7fd
type: usecase
title: Choose the units
level: user-goal
actor: Weather watcher
secondary_actors: []
contexts: [weather]
concepts: [StationSettings, WeatherReport]
extends:
needs: [UC-001]
requirement: [REQ-004]
realises: [FR-012, FR-014]
status: approved
---

# UC-005: Choose the units

## Goal

The figures show in units the watcher reads easily.

**Trigger:** the watcher prefers other units.

## Preconditions

- The station has started.

## Analysis

StationSettings, WeatherReport, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-005-analysis-class.puml) · [robustness](diagrams/uc-005-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `chooseUnits(kind, unit)` | 1-3, 1a | the kind has more than one unit | the settings hold the unit; kept; the display redrawn | AC-005-01, AC-005-02, AC-005-03 |

## Design

In the weather hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-005-design-sequence.puml) · [design class diagram](diagrams/uc-005-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `chooseUnits` | ChooseUnitsService | application | controller | the use case's one entry point behind `weather.ChooseUnits` |
| units | StationSettings | domain | mechanism: units | decided once in the hexagons page |
| keeping | weather.Store | port | mechanism: keeping | decided once in the hexagons page |
| `create(figures, now)` | WeatherReport | domain | creator | it holds the state the step changes or reads |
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

1. The watcher chooses units, then a measurement: temperature, pressure or wind speed.
2. The watcher picks a unit.
3. The system keeps the choice and redraws the display in it.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-005-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. The watcher chooses units, then a measur"] --> S2
  S2["2. The watcher picks a unit."] --> S3
  S3["3. The system keeps the choice and redraws "]
```

## Extensions

- **1a.** The watcher picks wind direction or humidity: the system says there is only one unit.

## Postconditions

- Every figure of that kind, the extremes included, shows in the chosen unit, also after a power loss.

## Business rules

- none.

## Acceptance criteria

In [UC-005.feature](UC-005.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
