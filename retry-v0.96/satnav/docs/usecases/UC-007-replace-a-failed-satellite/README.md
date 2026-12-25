---
id: UC-007
uid: 01a2adda-5497-74b9-9439-d0329f497d8f
type: usecase
title: Replace a failed satellite
level: user-goal
actor: Supervisor
secondary_actors: [Launch provider]
contexts: [constellation, operations]
concepts: [ReplacementProposal, Satellite, OrbitalSlot, LaunchCampaign, LaunchProvider]
extends:
needs: [UC-006, UC-004]
requirement: [REQ-004, REQ-011]
realises: [FR-021, FR-022, FR-026, NFR-020]
status: draft
---

# UC-007: Replace a failed satellite

## Goal

Within a week of a satellite failing, the supervisor has ordered its replacement, and its slot is free for a new launch campaign.

**Trigger:** A satellite is declared failed (UC-006 6a), or a satellite reaches the end of its life (UC-009).

## Preconditions

- The failed satellite's slot is known.
- The supervisor is on duty.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-007-analysis-class.puml) · [robustness](diagrams/uc-007-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `proposeReplacement(satellite)` | 1, 2 | the satellite is `Failed` | a ReplacementProposal with a spare and a launch slot, and the deadline one week from the failure | AC-007-01 |
| `orderReplacement(proposal, supervisor)` | 3, 4 | a spare is `Stored` | a launch campaign is opened for the spare into the slot (UC-004); the deadline met | AC-007-02, AC-007-03 |
| `releaseSlot(slot)` | 2 | the failed satellite has left the slot | the slot `Vacant` | AC-007-04, AC-007-05 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Constellation hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-007-design-sequence.puml) · [design class diagram](diagrams/uc-007-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the replacement operations | ReplaceSatelliteService | application | controller | it is the use case |
| pick a spare and set the deadline | ReplacementProposal | domain | creator | value object made from the failure |
| release a slot only when empty | OrbitalSlot | domain | information expert | RULE-016 |
| open the campaign | LaunchCampaign | domain | creator | same as UC-004 |
| ask for a launch slot | LaunchService | port | indirection |  |
| keep satellites, slots, campaigns | Satellites | port | mechanism: keeping |  |
| warn before the deadline | AlertSink | port | mechanism: alerting |  |
| record the order | AuditTrail | port | mechanism: audit |  |
| check the supervisor role | ReplaceSatelliteService | application | mechanism: who may do what |  |
| read the time | Clock | port | mechanism: time |  |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | A spare is reserved by the order's campaign (RULE-005): two replacements cannot take the same spare. |
| What else runs at the same time? | UC-004 runs the campaign this use case opens. UC-009 may be moving the failed satellite out of its slot: the slot is released only when that ends (RULE-016). A second failure may need the same spare: the first order wins and the second proposal names the next spare or none. |
| How consistent is it? | Proposal, order and campaign in one service; the campaign is the only aggregate that must be saved for the order to count. |
| What if a part crashes mid-way? | An order saved without a campaign is completed on restart. |
| What does the actor see while waiting? | The supervisor sees the deadline and days left. |
| What does it cost? | One spare per order; launch cost (OPEN-008). |
| Pattern and decision | none |

## Main success scenario

1. The system proposes a replacement: a stored spare, the next launch slot the provider offers, and the deadline one week from the failure.
2. The system releases the failed satellite's orbital slot once the satellite has left it.
3. The supervisor reviews the proposal and orders the replacement.
4. The system opens a launch campaign for the spare into the slot (UC-004) and records the order with its time against the deadline.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-007-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [OrbitalSlot lifecycle](../../ontology/constellation/diagrams/orbital-slot-states.puml) · [how OrbitalSlot moves here](diagrams/uc-007-state.puml)

```mermaid
flowchart TD
  S1["1. The system proposes a replacement: a stored spare, the next "]
  S2["2. The system releases the failed satellite's orbital slot once"]
  S3["3. The supervisor reviews the proposal and orders the replaceme"]
  S4["4. The system opens a launch campaign for the spare into the sl"]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S1 -- "1a. No spare is in storage" --> E0["the system says so in the proposal and alerts the super"]
  S2 -- "2a. The failed satellite is still in the slo" --> E1["the slot stays occupied; the system proposes retiring t"]
  S3 -- "3a. The deadline is less than a day away and" --> E2["the system alerts the supervisor every few hours with t"]
  S3 -- "3b. The person is not a supervisor" --> E3["the system refuses: 'Your role cannot do this.'"]
  S4 -- "4a. The deadline passes" --> E4["the system marks the order late and alerts the supervis"]
```

## Extensions

- **1a.** No spare is in storage: the system says so in the proposal and alerts the supervisor; the order waits for a spare (OPEN-008)
- **2a.** The failed satellite is still in the slot: the slot stays occupied; the system proposes retiring the satellite (UC-009) and releases the slot when it has left
- **3a.** The deadline is less than a day away and no order is made: the system alerts the supervisor every few hours with the time left
- **3b.** The person is not a supervisor: the system refuses: "Your role cannot do this."
- **4a.** The deadline passes: the system marks the order late and alerts the supervisor

## Postconditions

- On success: a replacement is ordered within a week, with a campaign open for the slot.
- On any failure: the slot is never released while a satellite is still in it.

## Business rules

- RULE-007: order a replacement within one week.
- RULE-016: release a slot only when its satellite has left.
- RULE-005: one campaign per satellite and slot.

## Acceptance criteria

In [UC-007.feature](UC-007.feature).

## Examples judged

| Scenario | From | Verdict | Became |
|---|---|---|---|
| No spare satellite is in storage when one fails | us | adopted (assumed) | AC-007-06 |
| A spare already in orbit is moved into the vacated slot | us, unverified | later (assumed): OPEN-008 |  |

## Open questions

- OPEN-004: when the week starts
- OPEN-008: spares and launch capacity on standby

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | When does the replacement week start? | at the failure declaration | assumed, not asked |
| 2026-12-25 | Is ordering the replacement a supervisor decision? | yes | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-007 first? | yes | not asked: nobody could answer; left for the user |
