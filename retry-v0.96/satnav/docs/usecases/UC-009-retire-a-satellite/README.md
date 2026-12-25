---
id: UC-009
uid: 01a2adda-549c-741a-8a3c-cd8cadef3195
type: usecase
title: Retire a satellite
level: user-goal
actor: Supervisor
secondary_actors: [Operator, Uplink station]
contexts: [constellation, navigation, operations]
concepts: [Satellite, OrbitalSlot, Manoeuvre, ServiceNotice, Telecommand]
extends:
needs: [UC-005]
requirement: [REQ-011, REQ-012]
realises: [FR-025, FR-026, FR-009]
status: draft
---

# UC-009: Retire a satellite

## Goal

A satellite at the end of its life, or failed, is moved out of its slot to a disposal orbit and made safe, its slot is free, and users were told in advance.

**Trigger:** The supervisor decides to retire a satellite (end of design life, low fuel, or failed).

## Preconditions

- The satellite is `Operational`, `Unusable` or `Failed`, and can still be commanded.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-009-analysis-class.puml) · [robustness](diagrams/uc-009-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `retireSatellite(satellite, supervisor, when)` | 1, 2 | the satellite can be commanded | a service notice published; a disposal manoeuvre `Planned` | AC-009-01, AC-009-02 |
| `commandDisposal(manoeuvre)` | 3, 4 | the notice time has come | the satellite stops broadcasting as usable; it moves to the disposal orbit | AC-009-03 |
| `confirmPassivated(satellite)` | 5, 6 | the satellite is in the disposal orbit | the satellite `Retired`; its slot `Vacant` | AC-009-04, AC-009-05 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Constellation hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-009-design-sequence.puml) · [design class diagram](diagrams/uc-009-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the retirement operations | RetireSatelliteService | application | controller | it is the use case |
| plan the disposal burn | Manoeuvre | domain | creator |  |
| move to Retired | Satellite | domain | information expert |  |
| release the slot when empty | OrbitalSlot | domain | information expert | RULE-016 |
| publish the notice to users | NoticePublisher | port | indirection | Navigation publishes notices |
| send disposal and passivation commands | SatelliteLink | port | mechanism: command authentication |  |
| keep satellites and slots | Satellites | port | mechanism: keeping |  |
| check the supervisor role | RetireSatelliteService | application | mechanism: who may do what |  |
| record the decision and commands | AuditTrail | port | mechanism: audit |  |
| tell others the satellite is retired | EventPublisher | port | mechanism: events |  |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | The satellite is locked against other campaigns and manoeuvres while retiring. |
| What else runs at the same time? | UC-007 may be waiting for the slot: it is released at step 6. UC-002 stops serving the satellite when it is no longer in service. UC-008 does not plan station-keeping for a retiring satellite. |
| How consistent is it? | Satellite, slot and notice in one service; the notice goes first. |
| What if a part crashes mid-way? | A disposal recorded but unconfirmed is checked from tracking on restart. |
| What does the actor see while waiting? | The supervisor sees the disposal progress. |
| What does it cost? | The last fuel goes to the disposal burn. |
| Pattern and decision | none |

## Main success scenario

1. The supervisor chooses to retire a satellite and sets when it leaves service.
2. The system publishes a service notice to users giving the time the satellite stops, and plans the disposal manoeuvre.
3. At that time the system marks the satellite unusable and stops its navigation broadcast.
4. The system commands the disposal burns that move the satellite out of its slot to the disposal orbit.
5. The system commands the satellite to empty its fuel and batteries and switch off its transmitter.
6. The system marks the satellite retired and releases its slot.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-009-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [Satellite lifecycle](../../ontology/constellation/diagrams/satellite-states.puml) · [how Satellite moves here](diagrams/uc-009-state.puml)

```mermaid
flowchart TD
  S1["1. The supervisor chooses to retire a satellite and sets when i"]
  S2["2. The system publishes a service notice to users giving the ti"]
  S3["3. At that time the system marks the satellite unusable and sto"]
  S4["4. The system commands the disposal burns that move the satelli"]
  S5["5. The system commands the satellite to empty its fuel and batt"]
  S6["6. The system marks the satellite retired and releases its slot"]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S4 --> S5
  S5 --> S6
  S1 -- "1a. The person is not a supervisor" --> E0["the system refuses: 'Your role cannot do this.'"]
  S2 -- "2a. The satellite is failed and must leave a" --> E1["the notice is published with immediate effect"]
  S4 -- "4a. The satellite does not respond" --> E2["the operator retries through other stations; after the "]
  S6 -- "6a. The satellite is still in the slot" --> E3["the slot is not released"]
```

## Extensions

- **1a.** The person is not a supervisor: the system refuses: "Your role cannot do this."
- **2a.** The satellite is failed and must leave at once: the notice is published with immediate effect
- **4a.** The satellite does not respond: the operator retries through other stations; after the agreed time the supervisor records it as uncontrolled and the slot stays occupied until it drifts out
- **6a.** The satellite is still in the slot: the slot is not released

## Postconditions

- On success: the satellite is retired in the disposal orbit, made safe; the slot is free; users were told.
- On any failure: the slot stays occupied while any satellite is in it.

## Business rules

- RULE-016: release a slot only when its satellite has left.
- RULE-010: commands are authenticated and recorded.

## Acceptance criteria

In [UC-009.feature](UC-009.feature).

## Open questions

- OPEN-010: satellite design life

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | How long ahead are users told of a retirement? | 7 days, or at once for a failed satellite | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-009 first? | yes | not asked: nobody could answer; left for the user |
