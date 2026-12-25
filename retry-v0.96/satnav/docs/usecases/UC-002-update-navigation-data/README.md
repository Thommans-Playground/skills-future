---
id: UC-002
uid: 01a2add1-f3ab-744b-9426-007f4d144866
type: usecase
title: Update the navigation data on the satellites
level: system-step
actor: none
secondary_actors: [Uplink station, Monitoring station, UTC time laboratory]
contexts: [navigation, integrity, constellation, ground]
concepts: [NavigationMessage, OrbitClockSolution, RangingMeasurement, SystemTime, Satellite, TimeLaboratory, NavigationMessageRejected]
extends:
needs: []
requirement: [REQ-001, REQ-002, REQ-008]
realises: [FR-002, FR-003, FR-004, FR-005, FR-006, FR-030, NFR-002, NFR-003, NFR-004, NFR-010, NFR-016]
status: draft
---

# UC-002: Update the navigation data on the satellites

## Goal

Every operational satellite holds a newly computed, independently checked navigation message before the one it is broadcasting expires, with no operator involved.

**Trigger:** The upload cycle timer: every 3 hours (NFR-002, assumed), or earlier for a satellite whose message will expire first.

## Preconditions

- Ranging measurements arrive from the monitoring stations (NFR-004).
- Constellation reports which satellites are in service and in automatic mode.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-002-analysis-class.puml) · [robustness](diagrams/uc-002-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `startUploadCycle(cycleTime)` | 1 | the previous cycle has finished | a cycle is open for every satellite in service | AC-002-01 |
| `computeSolutions(cycle)` | 2, 3 | measurements for the last period are in | one OrbitClockSolution per satellite; the system time steered to UTC | AC-002-01, AC-002-02, AC-002-03 |
| `buildMessages(cycle)` | 4 | solutions exist | one NavigationMessage per satellite, `Computed` | AC-002-01 |
| `checkMessage(message)` | 5 | the message is `Computed` | the message is `Checked`, or `Rejected` with a reason and `navigation.message_rejected` published | AC-002-04, AC-002-06 |
| `uploadMessage(message)` | 6, 7 | the message is `Checked`; the satellite is in automatic mode | the message is `Uploaded`; an audit record kept | AC-002-05, AC-002-07, AC-002-08 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Navigation hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-002-design-sequence.puml) · [design class diagram](diagrams/uc-002-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the cycle operations | UpdateNavigationDataService | application | controller | it is the use case |
| compute orbit and clock per satellite | OrbitClockDetermination | domain | pure fabrication | a domain service: the work spans many measurements and satellites; partitioned by satellite (Tactics, NFR-003) |
| make the message from a solution and the system time | NavigationMessage | domain | creator | the message holds what it carries |
| pass or reject a message against independent data | NavigationMessage | domain | information expert | it knows its own predicted ranges; the check data comes through a port |
| read measurements | MeasurementFeed | port | indirection | stations may change |
| read independent monitoring data | IndependentCheck | port | protected variations | Integrity owns that data (P1) |
| send to the satellite | Uplink | port | mechanism: command authentication | every upload is signed |
| know if the satellite may be commanded automatically | SatelliteStatus | port | mechanism: manual mode guard | RULE-009 lives in Constellation |
| read UTC | UtcReference | port | indirection | anti-corruption layer for the laboratory |
| keep messages | NavigationMessages | port | mechanism: keeping |  |
| tell others a message was rejected | EventPublisher | port | mechanism: events |  |
| alert the operator | AlertSink | port | mechanism: alerting |  |
| record the upload | AuditTrail | port | mechanism: audit |  |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 2 measurements | adapter in | MeasurementFeed | station data adapter |
| 3, 4 compute and build | core |  |  |
| 5 check | core + port | IndependentCheck | integrity data client |
| 6, 7 upload | core + port | Uplink | uplink station adapter |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | A cycle holds a lease on each satellite's next issue of data for the cycle (at most 15 minutes, NFR-003); a second cycle for the same satellite waits. |
| What else runs at the same time? | UC-001 broadcasts the current message meanwhile: the new one is used only from its switch-over time. UC-003 may set a satellite unusable mid-cycle: the health flag is read when the message is built and again before upload. UC-006 and UC-008 may put the satellite in manual mode or mark it unusable for a burn: the manual mode guard is asked just before each upload (6a). UC-014 may move control mid-cycle: only the centre in control uploads (RULE-013). |
| How consistent is it? | Per satellite: one transaction for its message; the cycle is a batch of independent per-satellite steps. |
| What if a part crashes mid-way? | A message left `Computed` or `Checked` by a crash is computed again in the next cycle; the satellite keeps broadcasting its current message meanwhile (RULE-002 still holds until it expires). |
| What does the actor see while waiting? | Operators see each cycle's result on the console; nobody waits. |
| What does it cost? | Computation scales with satellites (load.md); one more batch job per cycle. |
| Pattern and decision | Batch per satellite, partitioned (Tactics, NFR-003); no ADR yet. |

## Main success scenario

1. The upload cycle timer starts a cycle for every satellite in service.
2. The system takes the ranging measurements the monitoring stations delivered since the last cycle.
3. The system determines each satellite's orbit and clock offset, and steers the system time to UTC from the time laboratory's latest bulletin.
4. The system builds a new navigation message for each satellite from its orbit and clock and the system time.
5. The system checks each message against monitoring data independent of the data it was computed from.
6. The system asks Constellation whether the satellite is in automatic mode, and chooses an uplink station that sees the satellite.
7. The system uploads the message through the uplink station; the satellite confirms it holds it.
8. The system records the upload and closes the satellite's part of the cycle.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-002-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [NavigationMessage lifecycle](../../ontology/navigation/diagrams/navigation-message-states.puml) · [how NavigationMessage moves here](diagrams/uc-002-state.puml)

```mermaid
flowchart TD
  S1["1. The upload cycle timer starts a cycle for every satellite in"]
  S2["2. The system takes the ranging measurements the monitoring sta"]
  S3["3. The system determines each satellite's orbit and clock offse"]
  S4["4. The system builds a new navigation message for each satellit"]
  S5["5. The system checks each message against monitoring data indep"]
  S6["6. The system asks Constellation whether the satellite is in au"]
  S7["7. The system uploads the message through the uplink station; t"]
  S8["8. The system records the upload and closes the satellite's par"]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S4 --> S5
  S5 --> S6
  S6 --> S7
  S7 --> S8
  S2 -- "2a. Too few measurements for a satellite (a " --> E0["the system computes from the measurements it has if the"]
  S3 -- "3a. No new UTC bulletin" --> E1["the system keeps steering with the last offset and its "]
  S5 -- "5a. The message fails the check" --> E2["the message becomes Rejected, navigation.message_reject"]
  S6 -- "6a. The satellite is in manual mode" --> E3["the system does not upload, keeps the message Checked, "]
  S6 -- "6b. No uplink station sees the satellite bef" --> E4["the system alerts the operator with the time of expiry"]
  S7 -- "7a. The upload is not confirmed" --> E5["the system tries the next uplink station in view; after"]
  S3 -- "3b. The computation runs past 15 minutes" --> E6["the system uploads the messages ready so far and alerts"]
```

## Extensions

- **2a.** Too few measurements for a satellite (a station is down): the system computes from the measurements it has if they meet the minimum geometry; otherwise it skips the satellite this cycle and alerts the operator; the current message stays
- **3a.** No new UTC bulletin: the system keeps steering with the last offset and its predicted drift, and alerts the operator after 24 hours
- **5a.** The message fails the check: the message becomes Rejected, navigation.message_rejected is published, the operator is alerted, and the satellite keeps its current message
- **6a.** The satellite is in manual mode: the system does not upload, keeps the message Checked, and tells the operator who holds manual control
- **6b.** No uplink station sees the satellite before its current message expires: the system alerts the operator with the time of expiry
- **7a.** The upload is not confirmed: the system tries the next uplink station in view; after three failures it alerts the operator
- **3b.** The computation runs past 15 minutes: the system uploads the messages ready so far and alerts the operator, naming the satellites left

### At any step

- **\*a.** The control centre loses control mid-cycle (UC-014): the cycle stops; the standby centre starts a fresh cycle when it takes over; no satellite gets two uploads of different data with the same issue of data.

## Postconditions

- On success: each operational satellite in automatic mode holds a checked message valid beyond its current one.
- On any failure: no unchecked message is uploaded; every satellite keeps a valid current message until it expires.

## Business rules

- RULE-001: upload only checked messages.
- RULE-002: replace a message before it expires.
- RULE-009: no automatic commands in manual mode.
- RULE-010: commands are authenticated and recorded.

## Acceptance criteria

In [UC-002.feature](UC-002.feature).

## Open questions

- OPEN-005: whether routine uploads may run with no operator confirmation
- OPEN-007: cycle period, measurement rate and computation time are suggestions

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Are routine uploads made with no operator confirmation? | yes, in automatic mode; manual mode stops them | assumed, not asked |
| 2026-12-25 | What does the system do when a message fails its check? | keep the current message, reject the new one, alert | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-002 first? | yes | not asked: nobody could answer; left for the user |
