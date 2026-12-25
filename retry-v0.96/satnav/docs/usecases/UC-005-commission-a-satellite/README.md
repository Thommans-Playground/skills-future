---
id: UC-005
uid: 01a2adda-5491-789e-b52c-6a1cda691277
type: usecase
title: Check out and commission a satellite
level: user-goal
actor: Supervisor
secondary_actors: [Operator, Uplink station, Monitoring station]
contexts: [constellation, navigation, operations]
concepts: [Satellite, CheckoutTest, LaunchCampaign, OrbitalSlot, NavigationMessage, SatelliteStatusChanged]
extends:
needs: [UC-004, UC-002]
requirement: [REQ-003]
realises: [FR-015, FR-016, NFR-019, NFR-011]
status: draft
---

# UC-005: Check out and commission a satellite

## Goal

A satellite in its slot has passed every checkout test and is transmitting navigation information to users, and the campaign records the time from the start of launch preparation.

**Trigger:** The satellite reaches its slot (UC-004 step 8).

## Preconditions

- The satellite is `InCheckout`.
- Its campaign is `Launched`.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-005-analysis-class.puml) · [robustness](diagrams/uc-005-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `runCheckoutTest(satellite, test)` | 1, 2 | the satellite is `InCheckout` | the CheckoutTest has its result and time | AC-005-01, AC-005-05 |
| `listCheckoutResults(satellite)` | 3 | none | none: shows each test and its result | AC-005-02 |
| `declareOperational(satellite, supervisor)` | 4, 5, 6 | every checkout test has passed | the satellite `Operational`; the slot `Occupied`; the campaign `Completed` with its elapsed time; `constellation.satellite_status_changed` published | AC-005-03, AC-005-04, AC-005-06 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Constellation hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-005-design-sequence.puml) · [design class diagram](diagrams/uc-005-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the checkout operations | CommissionSatelliteService | application | controller | it is the use case |
| hold test results; refuse operational until all pass | Satellite | domain | information expert | RULE-006 reads its own tests |
| record one test result | CheckoutTest | domain | information expert |  |
| occupy the slot | OrbitalSlot | domain | information expert |  |
| complete the campaign with its time | LaunchCampaign | domain | information expert | it holds the clock |
| run tests on the satellite | SatelliteLink | port | mechanism: command authentication |  |
| tell Navigation to serve it | EventPublisher | port | mechanism: events | Navigation starts uploads (UC-002) |
| keep satellites, slots, campaigns | Satellites | port | mechanism: keeping |  |
| check the supervisor role | CommissionSatelliteService | application | mechanism: who may do what |  |
| record the declaration | AuditTrail | port | mechanism: audit |  |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | The satellite's checkout is one aggregate: two operators cannot record the same test at once (the second save fails and is retried with the fresh result). |
| What else runs at the same time? | UC-002 does not serve the satellite until the status-changed event; the first upload follows at once (not waiting 3 hours). UC-006 may raise an anomaly during checkout: a test fails (2a). The campaign clock's warning (UC-004 *a) keeps running. |
| How consistent is it? | Satellite, slot and campaign are three aggregates in one service, saved in order with the event last (outbox). |
| What if a part crashes mid-way? | A crash after the satellite is saved replays the slot and campaign steps from the event. |
| What does the actor see while waiting? | The supervisor sees each test's result and the hours left. |
| What does it cost? | Test time on the satellite and the stations. |
| Pattern and decision | Outbox for the status event; no ADR yet. |

## Main success scenario

1. The system runs the in-orbit checkout tests on the satellite in order: platform, clock, signal and transmission compliance.
2. The system records each test's result.
3. The supervisor reviews the results and the time used on the campaign clock.
4. The supervisor declares the satellite operational.
5. The system marks the satellite operational, the slot occupied and the campaign completed with its elapsed time, and tells Navigation to serve the satellite.
6. Navigation uploads the satellite's first navigation message (UC-002) and the satellite begins transmitting navigation information to users.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-005-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [Satellite lifecycle](../../ontology/constellation/diagrams/satellite-states.puml) · [how Satellite moves here](diagrams/uc-005-state.puml)

```mermaid
flowchart TD
  S1["1. The system runs the in-orbit checkout tests on the satellite"]
  S2["2. The system records each test's result."]
  S3["3. The supervisor reviews the results and the time used on the "]
  S4["4. The supervisor declares the satellite operational."]
  S5["5. The system marks the satellite operational, the slot occupie"]
  S6["6. Navigation uploads the satellite's first navigation message "]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S4 --> S5
  S5 --> S6
  S2 -- "2a. A test fails" --> E0["the system records the failure; an operator may re-run "]
  S4 -- "4a. A test has not passed" --> E1["the system refuses: 'Checkout test <name> has not passe"]
  S4 -- "4b. The person is not a supervisor" --> E2["the system refuses: 'Your role cannot do this.'"]
  S6 -- "6a. The satellite starts transmitting after " --> E3["the campaign is completed with its elapsed time marked "]
```

## Extensions

- **2a.** A test fails: the system records the failure; an operator may re-run it after a recovery command, or the supervisor may declare the satellite failed (UC-006)
- **4a.** A test has not passed: the system refuses: "Checkout test <name> has not passed"; the satellite stays in checkout
- **4b.** The person is not a supervisor: the system refuses: "Your role cannot do this."
- **6a.** The satellite starts transmitting after 168 hours from the start of launch preparation: the campaign is completed with its elapsed time marked late and the supervisor alerted

## Postconditions

- On success: the satellite is transmitting usable navigation information; slot Occupied; campaign Completed with its time.
- On any failure: a satellite with any test not passed never transmits as usable.

## Business rules

- RULE-006: operational only after checkout.
- RULE-001: its first message is checked before upload (UC-002).

## Acceptance criteria

In [UC-005.feature](UC-005.feature).

## Open questions

- OPEN-010: satellite design life
- OPEN-002: signal accuracy target used in the signal test

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Is transmission compliance one of the checkout tests? | yes (NFR-011) | assumed, not asked |
| 2026-12-25 | Must the first upload wait for the next cycle? | no: at once | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-005 first? | yes | not asked: nobody could answer; left for the user |
