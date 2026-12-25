---
id: UC-008
uid: 01a2adda-549a-7d37-9fa9-20994d3b2701
type: usecase
title: Keep a satellite in its orbital slot
level: user-goal
actor: Operator
secondary_actors: [Supervisor, Uplink station]
contexts: [constellation, navigation, operations]
concepts: [Manoeuvre, Satellite, OrbitalSlot, Telecommand, NavigationMessage, ServiceNotice]
extends:
needs: [UC-005]
requirement: [REQ-010, REQ-002]
realises: [FR-023, FR-024, FR-030, FR-032, FR-009, FR-010, NFR-006]
status: draft
---

# UC-008: Keep a satellite in its orbital slot

## Goal

A satellite drifting towards the edge of its slot is moved back by a planned, approved burn, and users are never given its signal as usable while it moves.

**Trigger:** The weekly drift prediction shows a satellite leaving its slot's tolerance within the planning horizon (assumed: 14 days).

## Preconditions

- The satellite is `Operational`.
- Its orbit and fuel are known.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-008-analysis-class.puml) · [robustness](diagrams/uc-008-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `predictDrift()` | 1 | none | satellites due to leave their tolerance are listed with the date | AC-008-01 |
| `planManoeuvre(satellite)` | 2 | the satellite is due | a Manoeuvre `Planned` with its burn time, size and fuel | AC-008-02 |
| `changeManoeuvre(manoeuvre, burnTime)` | 3a | the manoeuvre is `Planned` | the burn time or size is changed; the service notice changed | AC-008-09, AC-008-14 |
| `approveManoeuvre(manoeuvre, approver)` | 3 | the manoeuvre is `Planned` | the manoeuvre `Approved`; a service notice `Published` | AC-008-03, AC-008-08, AC-008-14 |
| `listNotices()` | 3 | none | none: published notices with their satellites and times | AC-008-16 |
| `commandBurn(manoeuvre)` | 4, 5 | the manoeuvre is `Approved`; the burn time arrives | the satellite `Unusable`; the manoeuvre `Executing`; commands recorded | AC-008-04, AC-008-05 |
| `confirmOrbit(manoeuvre)` | 6, 7 | the burn has ended | the manoeuvre `Completed`; the satellite `Operational` after a new message is uploaded | AC-008-06 |
| `cancelManoeuvre(manoeuvre, reason)` | 3b | the manoeuvre is `Planned` or `Approved` | the manoeuvre `Cancelled`; the service notice `Cancelled` | AC-008-10, AC-008-15 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Constellation hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-008-design-sequence.puml) · [design class diagram](diagrams/uc-008-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the station-keeping operations | KeepStationService | application | controller | it is the use case |
| predict drift and plan a burn | Manoeuvre | domain | creator | FlightDynamics in the core; the manoeuvre keeps the plan |
| move through its states | Manoeuvre | domain | information expert |  |
| mark unusable for the burn; back after | Satellite | domain | information expert | RULE-008 |
| send burn commands | SatelliteLink | port | mechanism: command authentication |  |
| hold the burn in manual mode | KeepStationService | application | mechanism: manual mode guard |  |
| set the health flag | HealthFlag | port | indirection |  |
| keep manoeuvres | Manoeuvres | port | mechanism: keeping |  |
| tell Navigation the satellite is unusable or back | EventPublisher | port | mechanism: events |  |
| publish, change and cancel the notice to users | NoticePublisher | port | indirection | Navigation owns notices |
| alert on failed burns | AlertSink | port | mechanism: alerting |  |
| record approvals and commands | AuditTrail | port | mechanism: audit |  |
| check who may approve | KeepStationService | application | mechanism: who may do what |  |
| time the burn | Clock | port | mechanism: time |  |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | One manoeuvre per satellite at a time; others wait. |
| What else runs at the same time? | UC-002 may upload during the burn: the satellite is unusable meanwhile and a new message is computed after the burn. UC-006 may raise an anomaly: an open anomaly holds the burn (4b). Several satellites may be kept at once, staggered so no more than one satellite per orbital plane is unusable at a time (assumed). |
| How consistent is it? | Manoeuvre then satellite then flag, in one service; flag before the burn command. |
| What if a part crashes mid-way? | A burn command recorded but not confirmed is checked from telemetry on restart before anything is resent. |
| What does the actor see while waiting? | The operator sees the plan, then the burn's progress. |
| What does it cost? | Fuel per burn; the satellite's life (OPEN-010). |
| Pattern and decision | none |

## Main success scenario

1. The system predicts each satellite's drift and lists those due to leave their slot's tolerance.
2. The system plans a station-keeping manoeuvre for the satellite: burn time, size and fuel.
3. The operator reviews the plan and passes it to the supervisor on duty, who approves it; the system publishes a service notice to users at least 48 hours before the burn.
4. At the burn time the system marks the satellite unusable in its signal, then commands the burn through an uplink station.
5. The satellite performs the burn; the system records each command.
6. The system confirms from tracking that the satellite is back within its slot's tolerance.
7. The system computes and uploads a new navigation message (UC-002), and marks the satellite usable again; the service notice expires.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-008-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [Manoeuvre lifecycle](../../ontology/constellation/diagrams/manoeuvre-states.puml) · [how Manoeuvre moves here](diagrams/uc-008-state.puml)

```mermaid
flowchart TD
  S1["1. The system predicts each satellite's drift and lists those d"]
  S2["2. The system plans a station-keeping manoeuvre for the satelli"]
  S3["3. The operator reviews the plan and passes it to the superviso"]
  S4["4. At the burn time the system marks the satellite unusable in "]
  S5["5. The satellite performs the burn; the system records each com"]
  S6["6. The system confirms from tracking that the satellite is back"]
  S7["7. The system computes and uploads a new navigation message (UC"]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S4 --> S5
  S5 --> S6
  S6 --> S7
  S3 -- "3a. The operator wants another burn time" --> E0["the operator changes the plan; the system re-checks it,"]
  S3 -- "3b. The manoeuvre is no longer needed" --> E1["the operator cancels it with a reason (a supervisor, on"]
  S3 -- "3c. Someone other than a supervisor tries to" --> E2["the system refuses: 'Your role cannot do this.'"]
  S4 -- "4a. The satellite is in manual mode" --> E3["the burn is held and the operator told"]
  S4 -- "4b. An anomaly is open for the satellite" --> E4["the burn is held until it is resolved"]
  S6 -- "6a. The satellite is not within tolerance af" --> E5["the manoeuvre fails, an anomaly is raised (UC-006) and "]
```

## Extensions

- **3a.** The operator wants another burn time: the operator changes the plan; the system re-checks it, and changes the service notice if one is published
- **3b.** The manoeuvre is no longer needed: the operator cancels it with a reason (a supervisor, once it is approved); the service notice is cancelled
- **3c.** Someone other than a supervisor tries to approve: the system refuses: "Your role cannot do this."
- **4a.** The satellite is in manual mode: the burn is held and the operator told
- **4b.** An anomaly is open for the satellite: the burn is held until it is resolved
- **6a.** The satellite is not within tolerance after the burn: the manoeuvre fails, an anomaly is raised (UC-006) and the satellite stays unusable

## Postconditions

- On success: the satellite is back in its slot, broadcasting a new message as usable.
- On any failure: the satellite's signal was marked unusable for the whole burn.

## Business rules

- RULE-008: unusable during a manoeuvre.
- RULE-009: no automatic commands in manual mode.
- RULE-010: commands are authenticated and recorded.

## Acceptance criteria

In [UC-008.feature](UC-008.feature).

## Open questions

- OPEN-010: satellite design life and fuel
- OPEN-007: how long ahead to predict drift

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Who approves a burn? | a supervisor, as the requirements assumed (FR-024) | assumed, not asked |
| 2026-12-25 | How far ahead is drift predicted? | 14 days, weekly | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-008 first? | yes | not asked: nobody could answer; left for the user |
