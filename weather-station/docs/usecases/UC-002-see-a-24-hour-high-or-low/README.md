---
id: UC-002
uid: 01a2ab56-fc95-799b-a47a-2a5f93e615ce
type: usecase
title: See a 24-hour high or low
level: user-goal
actor: Weather watcher
secondary_actors: []
contexts: [weather]
concepts: [DailyExtremes, Reading, StationSettings]
extends:
needs: [UC-001]
requirement: [REQ-003, REQ-005]
realises: [FR-009, FR-007, NFR-005]
status: approved
---

# UC-002: See a 24-hour high or low

## Goal

The watcher sees how high or low one measurement went in the last day, and when.

**Trigger:** the watcher wants one figure from the last day.

## Preconditions

- The station has been running (UC-001).

## Analysis

DailyExtremes, Reading, StationSettings, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-002-analysis-class.puml) · [robustness](diagrams/uc-002-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `showExtreme(kind, highOrLow)` | 1-3, 1a, 2a | a primary measurement is chosen | nothing changes; the display shows the extreme with its time, or missing, then the usual display | AC-002-01, AC-002-02, AC-002-03, AC-002-04 |

## Design

In the weather hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-002-design-sequence.puml) · [design class diagram](diagrams/uc-002-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `showExtreme` | ShowExtremeService | application | controller | the use case's one entry point behind `weather.ShowExtreme` |
| keeping | weather.Store | port | mechanism: keeping | decided once in the hexagons page |
| `extreme(highOrLow)` | DailyExtremes | domain | information expert | it holds the state the step changes or reads |
| units | StationSettings | domain | mechanism: units | decided once in the hexagons page |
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

1. The watcher presses the key for a primary measurement, then high or low.
2. The system shows that measurement's 24-hour high or low, in the chosen units, with its time.
3. After a few seconds, or a key press, the system returns to the usual display.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-002-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. The watcher presses the key for a primar"] --> S2
  S2["2. The system shows that measurement's 24-h"] --> S3
  S3["3. After a few seconds, or a key press, the"]
```

## Extensions

- **2a.** There are no readings yet for that measurement: the system shows it as missing.
- **1a.** The watcher presses a key that is not a primary measurement: nothing changes.

## Postconditions

- Nothing changes.

## Business rules

- RULE-001.

## Acceptance criteria

In [UC-002.feature](UC-002.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
