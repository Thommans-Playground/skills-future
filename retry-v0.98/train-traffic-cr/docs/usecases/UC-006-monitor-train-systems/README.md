---
id: UC-006
uid: 01a2affb-8529-7dcd-9393-a162955e750b
type: usecase
title: Monitor train systems
level: user-goal
actor: Dispatcher
secondary_actors: [OnboardComputer, Maintenance engineer]
contexts: [train-health, railway]
concepts: [OnboardReading, NormalRange, ReadingOutOfRange, OnboardSystem, Train, OnboardComputer]
extends:
needs: []
requirement: [REQ-002, REQ-004]
realises: [FR-016, FR-017, FR-018]
status: approved
---

# UC-006: Monitor train systems

## Goal

The state of every train's onboard systems is known as it is read, and a reading outside its normal range is brought to the dispatcher's attention at once.

**Trigger:** A train's onboard computer sends a reading; or the dispatcher or a maintenance engineer opens a train's onboard state.

## Preconditions

- The train and its onboard systems are known to the railway context.
- Each measure has a normal range (OPEN-011).

## Analysis

Each onboard reading is checked against its normal range. Diagrams: [analysis class diagram](diagrams/uc-006-analysis-class.puml) · [robustness](diagrams/uc-006-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `receiveReading(reading)` | 1 | the reading names a known train and onboard system | the reading is kept as the system's latest; if outside its normal range (RULE-013), reading.out-of-range is sent and UC-004 raises an alert | AC-006-01, AC-006-02, AC-006-04, AC-006-05 |
| `onboardState(train)` | 4 | the person is a dispatcher of the train's region or a maintenance engineer | nothing changes; the latest reading of each onboard system, with its normal range, is returned | AC-006-03, AC-006-06 |

## Design

Placed in the train-health hexagon; readings come through the onboard feed, the state is read through the console. Diagrams: [design sequence](diagrams/uc-006-design-sequence.puml) · [design class diagram](diagrams/uc-006-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive readings and reads | MonitorOnboardService | application | controller | it is the use case |
| judge a reading out of range (RULE-013) | NormalRange | domain | information expert | it holds the bounds |
| know trains and onboard systems | `health.Network` | port | protected variations | railway owns them |
| keep readings | `health.Store` | port | mechanism: keeping | decided once |
| announce reading.out-of-range | `health.Events` | port | mechanism: events | decided once |
| check who may see the train | MonitorOnboardService | application | mechanism: who may do what | decided once |
| keep readings for the history | `health.Store` | port | mechanism: history | kept as the record, OPEN-014 |

### Placed in the hexagon

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1 readings in | driving adapter | `health.ReceiveOnboardReadings` | `feeds/onboard` (not chosen) |
| 2, 3 judge and keep | core | `health.Store`, `health.Events` | `store/postgres`, `events/broker` |
| 4 the console | driving adapter | `health.Onboard` | `api/health` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing beyond one insert per reading |
| What else runs at the same time? | UC-007 reads the same readings to predict failures; readings of one train arrive in order |
| How consistent is it? | one insert per reading; the alert follows by event within a second |
| What if a part crashes mid-way? | an unsaved reading is lost and the next replaces it; a saved one's event is re-sent from the outbox |
| What does the actor see while waiting? | the latest saved readings, each with its time |
| What does it cost? | 2000 readings a second (load.md, assumed): batched inserts |
| Pattern and decision | Transactional Outbox; batch inserts (performance) |

## Main success scenario

1. A train's onboard computer sends a reading of one of its onboard systems.
2. The system checks the reading against that measure's normal range (RULE-013).
3. The reading is within its range: the system keeps it as the system's latest.
4. The dispatcher opens the train's onboard state.
5. The system shows the latest reading of each onboard system, with its normal range and when it was read.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-006-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. reading arrives"] --> S2
  S2["2. check its range"] --> S3
  S3["3. keep it"] --> S4
  S4["4. open the train"] --> S5
  S5["5. show each system"]
  S2 -- "2a. unknown train or system" --> E2a["discarded, logged"]
  S3 -- "3a. out of range" --> E3a["kept, alert"]
  S4 -- "4a. not allowed" --> E4a["refused"]
```

## Extensions

- **2a.** The reading names an unknown train or onboard system: the system discards and logs it.
- **3a.** The reading is outside its normal range: the system keeps it, marks it out of range, and announces it, so UC-004 alerts the dispatchers of the train's region "IC 101: brake pressure out of range".
- **4a.** The dispatcher does not run the train's region: the system refuses with "You cannot do this for that region."

### At any step

- **\*a.** The same reading arrives twice: the second has no effect.
- **\*b.** A maintenance engineer opens the train's onboard state: the system shows it as in step 5.

## Postconditions

- On success: every reading is kept; an out-of-range reading has been announced.
- On any failure: a reading that could not be kept is logged; the last kept reading stays the latest.

## Business rules

- RULE-013: out of normal range

## Acceptance criteria

In [UC-006.feature](UC-006.feature).

## State

No lifecycle state changes: readings are kept, never moved through states.

## Examples judged

| Example (from its request) | Verdict | Became |
|---|---|---|
| Brake pressure drops below its normal range | adopted | AC-006-02 |

## Open questions

- OPEN-011: which onboard readings arrive, and their normal ranges
- OPEN-014: how long readings are kept

## Asked

As VBench's asked reference says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Who may see a train's onboard state? | dispatchers of its region and maintenance engineers | assumed: dispatchers of its region and maintenance engineers |
| 2026-12-26 | Gate 1: run /vbench:review-usecase UC-006 first? | yes | assumed: no (nobody to approve a review run; offered, not run) |
| 2026-12-26 | Approve UC-006? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve UC-006? | yes | yes (the user, 2026-12-26: "approve all when it's done") |
