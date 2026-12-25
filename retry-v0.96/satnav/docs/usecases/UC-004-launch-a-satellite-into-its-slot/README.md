---
id: UC-004
uid: 01a2adda-548d-7f5d-b20b-d514afc0d9ea
type: usecase
title: Launch a satellite into its orbital slot
level: user-goal
actor: Supervisor
secondary_actors: [Launch provider, Uplink station]
contexts: [constellation, operations]
concepts: [LaunchCampaign, PreparationStep, Satellite, OrbitalSlot, Manoeuvre, Telemetry, Telecommand, LaunchProvider]
extends:
needs: []
requirement: [REQ-003, REQ-002]
realises: [FR-011, FR-012, FR-013, FR-014, FR-017, FR-026, FR-027, NFR-019]
status: draft
---

# UC-004: Launch a satellite into its orbital slot

## Goal

A stored satellite has been prepared, launched and manoeuvred into its orbital slot, ready for checkout, with the campaign clock showing how much of the 168 hours is used.

**Trigger:** The supervisor decides to fill a vacant orbital slot (a new slot, or a replacement ordered in UC-007).

## Preconditions

- The supervisor is signed in with the supervisor role.
- A launch slot with the launch provider is available within the campaign's window (OPEN-008).

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-004-analysis-class.puml) · [robustness](diagrams/uc-004-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `listSlotsAndSatellites()` | 1 | none | none: shows each orbital slot and satellite with its state | AC-004-01 |
| `openCampaign(satellite, slot)` | 2 | the satellite is `Stored`; the slot is `Vacant` | a LaunchCampaign `Preparing` with its clock started; the slot `Reserved`; the satellite `InPreparation` | AC-004-02, AC-004-08 |
| `recordStep(campaign, step)` | 3 | the campaign is `Preparing` | the PreparationStep has its time and who recorded it | AC-004-03 |
| `reportLiftOff(campaign)` | 4 | every preparation step is done | the campaign `Launched`; the satellite `Launched` | AC-004-04 |
| `reportSeparation(campaign)` | 5, 6 | the campaign is `Launched` | telemetry acquired; the satellite `Placing` | AC-004-05 |
| `placeInSlot(satellite)` | 7, 8 | the satellite is `Placing` | placement manoeuvres done; the satellite `InCheckout` | AC-004-06 |
| `abortCampaign(campaign, reason)` | 3a | the campaign is `Preparing` | the campaign `Aborted`; the satellite `Stored`; the slot `Vacant` | AC-004-09 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Constellation hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-004-design-sequence.puml) · [design class diagram](diagrams/uc-004-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the campaign operations | RunLaunchCampaignService | application | controller | it is the use case |
| start and read the campaign clock | LaunchCampaign | domain | information expert | it holds the clock and deadline |
| make the campaign | LaunchCampaign | domain | creator | aggregate root of its steps |
| record each step | PreparationStep | domain | information expert | part of the campaign |
| move the satellite through its states | Satellite | domain | information expert | it owns its lifecycle |
| reserve the slot | OrbitalSlot | domain | information expert | it owns its state; RULE-005 |
| plan placement burns | Manoeuvre | domain | creator | FlightDynamics plans; the manoeuvre is kept |
| order the launch; hear reports | LaunchService | port | indirection | anti-corruption layer for the provider |
| acquire telemetry; send commands | SatelliteLink | port | mechanism: command authentication |  |
| keep campaigns, satellites, slots, manoeuvres | LaunchCampaigns | port | mechanism: keeping |  |
| read the time | Clock | port | mechanism: time | the campaign clock |
| check the supervisor role | RunLaunchCampaignService | application | mechanism: who may do what |  |
| warn when the clock runs late | AlertSink | port | mechanism: alerting |  |
| record decisions and commands | AuditTrail | port | mechanism: audit |  |

### Phases

| Phase | What happens | Context | State after |
|---|---|---|---|
| 1. Prepare | steps recorded against the clock | constellation | `Preparing` |
| 2. Launch | lift-off reported by the provider | constellation | `Launched` |
| 3A. Place | contact made; burns bring it to its slot | constellation | satellite `InCheckout` |
| 3B. Lost | launch failed or no contact | constellation | `Failed` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | The slot is reserved for the campaign's whole life (RULE-005): a second campaign for it is refused. |
| What else runs at the same time? | Other campaigns may run at once for other slots; UC-007 opens this use case for a replacement. The upload cycle (UC-002) ignores the satellite until it is operational. UC-008's drift prediction ignores satellites still Placing. |
| How consistent is it? | One transaction per aggregate; campaign, satellite and slot change in one service, in order: campaign, then satellite, then slot, each idempotent. |
| What if a part crashes mid-way? | A crash after the campaign is saved but before the slot is reserved is finished on restart from the campaign's state. |
| What does the actor see while waiting? | The supervisor sees the campaign clock and the steps left. |
| What does it cost? | A launch contract and a ground spare (OPEN-008). |
| Pattern and decision | none |

## Main success scenario

1. The supervisor looks at the orbital slots and satellites, and picks a stored satellite for a vacant slot.
2. The supervisor opens a launch campaign; the system reserves the slot, starts the campaign clock and shows the deadline.
3. As each preparation step is done (fuelling, final tests, mating to the launcher), the supervisor records it; the system shows the time used.
4. The launch provider reports lift-off; the system marks the campaign and the satellite launched.
5. The launch provider reports separation.
6. The system acquires the satellite's telemetry through an uplink station and takes command of it.
7. The system plans the placement manoeuvres and commands them.
8. The satellite reaches its slot; the system marks it ready for checkout (UC-005) and shows the time used.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-004-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [Satellite lifecycle](../../ontology/constellation/diagrams/satellite-states.puml) · [how Satellite moves here](diagrams/uc-004-state.puml)

```mermaid
flowchart TD
  S1["1. The supervisor looks at the orbital slots and satellites, an"]
  S2["2. The supervisor opens a launch campaign; the system reserves "]
  S3["3. As each preparation step is done (fuelling, final tests, mat"]
  S4["4. The launch provider reports lift-off; the system marks the c"]
  S5["5. The launch provider reports separation."]
  S6["6. The system acquires the satellite's telemetry through an upl"]
  S7["7. The system plans the placement manoeuvres and commands them."]
  S8["8. The satellite reaches its slot; the system marks it ready fo"]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S4 --> S5
  S5 --> S6
  S6 --> S7
  S7 --> S8
  S2 -- "2a. The slot is not vacant, or the satellite" --> E0["the system refuses: 'Slot is occupied' or 'Satellite is"]
  S2 -- "2b. The person is not a supervisor" --> E1["the system refuses: 'Your role cannot do this.'"]
  S3 -- "3a. The supervisor calls the campaign off be" --> E2["the campaign is aborted with the reason; the satellite "]
  S4 -- "4a. The launch is delayed" --> E3["the campaign clock keeps running; past its warning time"]
  S5 -- "5a. The launch fails" --> E4["the campaign fails; the satellite is lost; the slot is "]
  S6 -- "6a. No telemetry within the expected time af" --> E5["the system keeps searching through every station and al"]
  S7 -- "7a. A placement burn goes off nominal" --> E6["the system raises an anomaly (UC-006) and replans"]
```

## Extensions

- **2a.** The slot is not vacant, or the satellite is not stored: the system refuses: "Slot is occupied" or "Satellite is not in storage"; nothing changes
- **2b.** The person is not a supervisor: the system refuses: "Your role cannot do this."
- **3a.** The supervisor calls the campaign off before launch: the campaign is aborted with the reason; the satellite goes back to storage and the slot is vacant
- **4a.** The launch is delayed: the campaign clock keeps running; past its warning time the supervisor is alerted with the hours left
- **5a.** The launch fails: the campaign fails; the satellite is lost; the slot is vacant again; the supervisor is alerted
- **6a.** No telemetry within the expected time after separation: the system keeps searching through every station and alerts the supervisor; after the agreed search time the supervisor may declare the satellite lost
- **7a.** A placement burn goes off nominal: the system raises an anomaly (UC-006) and replans

### At any step

- **\*a.** The campaign clock passes its warning time (assumed: 120 of 168 hours) before the satellite transmits: the supervisor is alerted with the hours left.

## Postconditions

- On success: the satellite is in its slot and ready for checkout; the campaign shows the time used.
- On any failure: a failed or aborted campaign leaves the slot vacant and says why.

## Business rules

- RULE-005: one campaign per satellite and slot.
- RULE-016: release a slot only when its satellite has left.
- RULE-010: commands are authenticated and recorded.

## Acceptance criteria

In [UC-004.feature](UC-004.feature).

## Examples judged

| Scenario | From | Verdict | Became |
|---|---|---|---|
| The launch is delayed by weather; the campaign clock keeps running | us | adopted (assumed) | AC-004-11 |
| The launch fails and the satellite is lost; the slot is released | us | adopted (assumed) | AC-004-12 |
| No telemetry comes after separation | us | adopted (assumed) | AC-004-13 |

## Open questions

- OPEN-008: spares and launch capacity on standby
- OPEN-004: when the replacement week starts

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | When does the campaign clock warn? | at 120 of 168 hours, a suggestion | assumed, not asked |
| 2026-12-25 | Can a campaign be called off before launch? | yes, by a supervisor, with a reason | assumed, not asked |
| 2026-12-25 | Can operators list satellites and slots by state? | yes | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-004 first? | yes | not asked: nobody could answer; left for the user |
