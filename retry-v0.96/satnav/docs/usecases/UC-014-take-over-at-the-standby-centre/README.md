---
id: UC-014
uid: 01a2adda-54a6-7e95-8b3e-30e1b43fc0a7
type: usecase
title: Take over control at the standby control centre
level: user-goal
actor: Supervisor
secondary_actors: [Operator]
contexts: [ground, navigation, constellation, operations]
concepts: [ControlCentre, CommunicationLink, AuditRecord, Alert]
extends:
needs: [UC-011]
requirement: [REQ-007, REQ-002]
realises: [FR-038, FR-039, NFR-026, NFR-018, NFR-009]
status: draft
---

# UC-014: Take over control at the standby control centre

## Goal

When the control centre in control is lost, the standby centre has control within an hour, with data at most 5 minutes old, and the satellites never get commands from two centres.

**Trigger:** The centre monitor reports the prime control centre lost (or a supervisor decides to move control, assumed).

## Preconditions

- The standby centre is `Standby`, in step with the prime.
- A supervisor is on duty at the standby centre.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-014-analysis-class.puml) · [robustness](diagrams/uc-014-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `syncStandby(centre)` | before 1 | the standby is reachable | the standby's data is at most 5 minutes behind | AC-014-01 |
| `reportCentreLost(centre)` | 1, 2 | the centre is `Prime` | the centre `Lost`; the supervisor at the standby alerted | AC-014-02 |
| `startTakeover(centre, supervisor)` | 3, 4 | the other centre is `Lost` or has handed over; the person is a supervisor | the standby `TakingOver`; the old prime fenced off from commanding | AC-014-03, AC-014-06, AC-014-07 |
| `confirmControl(centre)` | 5, 6 | the standby is `TakingOver` and its checks pass | the standby `Prime`; automatic work resumes; recorded | AC-014-04, AC-014-05 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Ground hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-014-design-sequence.puml) · [design class diagram](diagrams/uc-014-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the takeover operations | TakeOverControlService | application | controller | it is the use case |
| allow one centre in control | ControlCentre | domain | information expert | RULE-013 |
| keep the standby in step; fence the old prime | StandbySync | port | mechanism: failover | replication technology not chosen |
| keep centres | ControlCentres | port | mechanism: keeping |  |
| alert the supervisor | AlertSink | port | mechanism: alerting |  |
| check the supervisor role | TakeOverControlService | application | mechanism: who may do what |  |
| record the takeover | AuditTrail | port | mechanism: audit |  |
| time the takeover | Clock | port | mechanism: time |  |
| tell other hexagons control moved | EventPublisher | port | mechanism: events |  |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | The control lease: only the centre holding it commands; the takeover fences the old prime before the lease moves (RULE-013). |
| What else runs at the same time? | UC-002 stops at the old prime and starts a fresh cycle at the new one. UC-003 runs at both centres' monitoring, but only the centre in control sends flags. UC-006 manual control held by an operator at the lost centre passes to the supervisor taking over. UC-011 may have caused the loss (all links down): the old prime may still be alive, hence fencing. |
| How consistent is it? | Strong: one lease, one holder. |
| What if a part crashes mid-way? | A takeover interrupted stays TakingOver and is resumed by the supervisor; the old prime stays fenced. |
| What does the actor see while waiting? | The supervisor sees the checklist and the elapsed time. |
| What does it cost? | A second staffed centre; replication. |
| Pattern and decision | Lease and fencing; replication ADR not started. |

## Main success scenario

1. The centre monitor reports the prime control centre lost.
2. The system marks it lost and alerts the supervisor on duty at the standby centre.
3. The supervisor starts the takeover.
4. The system fences off the lost centre so it can no longer command satellites or uplink stations, and checks the standby's data is in step.
5. The system confirms the standby centre holds control and its uplink, monitoring and power links are working.
6. The system makes the standby the centre in control, resumes automatic work (UC-002, UC-003), and records the takeover with its time.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-014-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [ControlCentre lifecycle](../../ontology/ground/diagrams/control-centre-states.puml) · [how ControlCentre moves here](diagrams/uc-014-state.puml)

```mermaid
flowchart TD
  S1["1. The centre monitor reports the prime control centre lost."]
  S2["2. The system marks it lost and alerts the supervisor on duty a"]
  S3["3. The supervisor starts the takeover."]
  S4["4. The system fences off the lost centre so it can no longer co"]
  S5["5. The system confirms the standby centre holds control and its"]
  S6["6. The system makes the standby the centre in control, resumes "]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S4 --> S5
  S5 --> S6
  S3 -- "3a. The person is not a supervisor" --> E0["the system refuses: 'Your role cannot do this.'"]
  S3 -- "3b. The prime is not lost and has not handed" --> E1["the system refuses: 'The other centre still holds contr"]
  S4 -- "4a. The standby's data is more than 5 minute" --> E2["the system says how old, and the supervisor decides to "]
  S5 -- "5a. A check fails" --> E3["the system shows which; the takeover stays under way un"]
  S6 -- "6a. The takeover runs past 1 hour" --> E4["the takeover completes with its time marked late (NFR-0"]
  S6 -- "6b. The lost centre returns" --> E5["it comes back as the standby, in step, never as a secon"]
```

## Extensions

- **3a.** The person is not a supervisor: the system refuses: "Your role cannot do this."
- **3b.** The prime is not lost and has not handed over: the system refuses: "The other centre still holds control"
- **4a.** The standby's data is more than 5 minutes old: the system says how old, and the supervisor decides to go on (recorded) or wait
- **5a.** A check fails: the system shows which; the takeover stays under way until the supervisor fixes or overrides it (recorded)
- **6a.** The takeover runs past 1 hour: the takeover completes with its time marked late (NFR-026)
- **6b.** The lost centre returns: it comes back as the standby, in step, never as a second prime

## Postconditions

- On success: one centre is in control; the takeover recorded with its time and data age.
- On any failure: no satellite ever receives commands from two centres.

## Business rules

- RULE-013: one centre in control.
- RULE-010: commands are authenticated and recorded.

## Acceptance criteria

In [UC-014.feature](UC-014.feature).

## Open questions

- OPEN-012: a fault common to both centres
- OPEN-002: takeover time and data loss are suggestions

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Is the takeover started by a supervisor, not automatically? | yes: a person decides | assumed, not asked |
| 2026-12-25 | Can the supervisor go on with data older than 5 minutes? | yes, recorded | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-014 first? | yes | not asked: nobody could answer; left for the user |
