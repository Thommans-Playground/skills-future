---
id: UC-004
uid: 01a2ab56-fc96-7086-8ac4-b32a522bb1b5
type: usecase
title: Set the time and date
level: user-goal
actor: Weather watcher
secondary_actors: []
contexts: [weather]
concepts: [DailyExtremes, Reading]
extends:
needs: [UC-006]
requirement: [REQ-007]
realises: [FR-011]
status: approved
---

# UC-004: Set the time and date

## Goal

The clock shows the right time, so the extremes carry the right times.

**Trigger:** the clock is wrong, or power came back without it.

## Preconditions

- The station has started.

## Analysis

DailyExtremes, Reading, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-004-analysis-class.puml) · [robustness](diagrams/uc-004-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `setClock(dateTime)` | 1-3, 2a, 3a | the date and time exist | the clock is set; the extremes' window follows it | AC-004-01, AC-004-02, AC-004-03 |

## Design

In the weather hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-004-design-sequence.puml) · [design class diagram](diagrams/uc-004-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `setClock` | SetClockService | application | controller | the use case's one entry point behind `weather.SetClock` |
| the time | weather.Clock | port | mechanism: the time | decided once in the hexagons page |
| `dropOlderThan(dateTime)` | DailyExtremes | domain | information expert | it holds the state the step changes or reads |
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

1. The watcher chooses set clock.
2. The watcher enters the time and date.
3. The system sets the clock and shows the new time.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-004-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. The watcher chooses set clock."] --> S2
  S2["2. The watcher enters the time and date."] --> S3
  S3["3. The system sets the clock and shows the "]
```

## Extensions

- **2a.** The date does not exist (31 April): the system refuses it.
- **3a.** The clock moves back or forward by more than a day: the system keeps the extremes but their 24-hour window now runs from the new time. (RULE-001)

## Postconditions

- On success: the clock shows the entered time.
- On any failure: the clock is as it was.

## Business rules

- RULE-001.

## Acceptance criteria

In [UC-004.feature](UC-004.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
