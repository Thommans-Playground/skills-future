---
id: UC-001
uid: 01a2affb-851b-7ccc-a91b-5a035f878cdd
type: usecase
title: Track train location
level: system-step
actor: none
secondary_actors: [NavstarGps, LocationSensor]
contexts: [train-tracking, railway]
concepts: [TrackedTrain, PositionFix, SensorReading, PositionEstimator, NavstarGps, LocationSensor, PositionDetermined, PositionLost, Train]
extends:
needs: []
requirement: [REQ-005, REQ-014]
realises: [FR-007, FR-008, FR-009, NFR-001, NFR-002, NFR-004, NFR-010]
status: approved
---

# UC-001: Track train location

## Goal

Every train's latest position and speed are known to within 10 yards and 1.5 mph, with whether it is tracked, degraded or lost, so that routing, monitoring and collision avoidance act on true positions.

**Trigger:** A GPS receiver or one of the system's own location sensors sends a reading for a train; or a train's reporting interval passes with no fix (a timer).

## Preconditions

- The train is known to the railway context by its train number.
- The train's reporting interval is set (its value is OPEN-003).

## Analysis

A sensor reading becomes a position fix, which changes the tracked train's state. Diagrams: [analysis class diagram](diagrams/uc-001-analysis-class.puml) · [robustness](diagrams/uc-001-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `receiveReading(reading)` | 1 | the reading names a train and a source | a PositionFix is made from the reading and the train's recent readings; if accurate (RULE-007), it is the TrackedTrain's latest fix and its status is tracked or degraded (RULE-005); position.determined is sent | AC-001-01, AC-001-02, AC-001-03, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09 |
| `checkReporting(now)` | *a | the timer fires | each TrackedTrain with no fix within its reporting interval is lost (RULE-006); position.lost is sent for each | AC-001-04 |

## Design

Placed in the train-tracking hexagon: the feeds are driving adapters, the core holds the rule. Diagrams: [design sequence](diagrams/uc-001-design-sequence.puml) · [design class diagram](diagrams/uc-001-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `receiveReading` | TrackTrainService | application | controller | it is the use case |
| receive `checkReporting` | TrackTrainService | application | controller | the same use case, started by the timer |
| know the train | `tracking.Network` | port | protected variations | railway owns trains |
| combine readings into a fix | PositionEstimator | domain | pure fabrication | combining sources is work, not a thing (ontology) |
| judge the fix's accuracy (RULE-007) | PositionFix | domain | information expert | it holds its estimated errors |
| move between tracked, degraded and lost | TrackedTrain | domain | information expert | it holds its status and latest fix |
| save the tracked train and its fix | `tracking.Store` | port | mechanism: keeping | decided once on the hexagons page |
| send position.determined and position.lost after the save | `tracking.Events` | port | mechanism: events | decided once; transactional outbox |
| read the time | `tracking.Clock` | port | mechanism: time | one time source for every hexagon |
| drop a reading seen before | `tracking.Store` | port | mechanism: keeping | the unique guard on train and time |

### Placed in the hexagon

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1 a reading arrives | driving adapter | `tracking.ReceiveReadings` | `feeds/gps`, `feeds/location-sensors` (not chosen) |
| 2 to 4 fix and state | core | — | — |
| 4 save | core | `tracking.Store` | `store/postgres` |
| 5 publish | core | `tracking.Events` | `events/broker` (not chosen) |
| *a the timer | driving adapter | `tracking.CheckReporting` | `timer/reporting` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | the one TrackedTrain row, for the length of one save; readings for a train are handled one at a time (partitioned by train) |
| What else runs at the same time? | the reporting timer (*a) for the same train: it must not mark lost a train whose fix is being saved, so both go through the same per-train queue; UC-005 and UC-004 read positions only through position.determined, never a half-saved fix |
| How consistent is it? | one transaction per fix inside train-tracking; other hexagons see it through events, a fraction of a second later |
| What if a part crashes mid-way? | an unsaved fix is lost and the next reading replaces it; a saved fix's event is re-sent from the outbox; consumers drop repeats |
| What does the actor see while waiting? | no actor: dispatchers see the result through UC-004 |
| What does it cost? | about 1.7 GB of fixes a day for 200 trains (load.md, assumed); keeping time is OPEN-014 |
| Pattern and decision | Transactional Outbox, so an event is never lost after a save; Anti-Corruption Layer in each feed adapter; no ADR yet (broker and feeds open) |

## Main success scenario

1. A GPS receiver or one of the system's own location sensors sends a reading for a train.
2. The system combines the reading with the train's other recent readings into a position fix: position along the track, speed, the estimated error of each, and the sources used.
3. The system checks the fix's estimated errors are within 10 yards and 1.5 mph (RULE-007).
4. The system records the fix as the train's position; the fix used GPS, so the train is tracked.
5. The system announces that the train's position is determined.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-001-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [TrackedTrain lifecycle](../../ontology/train-tracking/diagrams/tracked-train-states.puml) · [this use case's state view](diagrams/uc-001-state.puml)

```mermaid
flowchart TD
  S1["1. reading arrives"] --> S2
  S2["2. combine into a fix"] --> S3
  S3["3. check accuracy"] --> S4
  S4["4. record fix: tracked"] --> S5
  S5["5. announce position"]
  S2 -- "2a. unknown train" --> E2a["discard and log"]
  S3 -- "3a. error too large" --> E3a["keep previous fix"]
  S4 -- "4a. no GPS" --> E4a["degraded"]
  S4 -- "4b. was lost or degraded, GPS back" --> E4b["tracked"]
```

## Extensions

- **2a.** The reading names a train the railway does not know: the system discards it and logs it; nothing else changes.
- **3a.** The fix's estimated position error is over 10 yards, or its speed error over 1.5 mph: the system does not use it, keeps the previous position, and logs it.
- **4a.** The fix used no GPS reading, only the system's own sensors: the train is degraded (RULE-005); the use case goes on at step 5.
- **4b.** The train was lost or degraded and the fix used GPS: the train is tracked again; the use case goes on at step 5.

### At any step

- **\*a.** The train's reporting interval passes with no fix: the system marks the train lost (RULE-006) and announces that its position is lost; UC-004 alerts the dispatcher and UC-005 assumes the worst (RULE-012).
- **\*b.** The same reading arrives twice: the second has no effect.

## Postconditions

- On success: the train's latest position and speed are known, its status is tracked or degraded, and its position is announced.
- On any failure: the previous position and status stay as they were, unless the reporting interval passed (*a).

## Business rules

- RULE-005: degraded without GPS
- RULE-006: lost after the reporting interval
- RULE-007: only accurate fixes are used

## Acceptance criteria

In [UC-001.feature](UC-001.feature).

## Examples judged

| Example (from its request) | Verdict | Became |
|---|---|---|
| A train enters a tunnel and loses GPS | adopted | AC-001-02 |
| GPS and the train's own sensors disagree by more than 10 yards | adopted: the fix's error is too large | AC-001-06 |
| A train stops reporting altogether | adopted | AC-001-04 |

## Open questions

- OPEN-002: what locates a train without GPS
- OPEN-003: the reporting interval and the oldest a position may be

## Asked

As VBench's asked reference says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Is a fix that misses the accuracy dropped, or used and flagged? | dropped, the previous position kept | assumed: dropped, the previous position kept |
| 2026-12-26 | Can a dispatcher list or filter trains by their tracking status? | yes, in UC-004's region picture | assumed: yes, in UC-004 |
| 2026-12-26 | Is closing a track section (TrackSection's move to unavailable) a use case of its own? | out for now: the trackside feed or a dispatcher closes it, with no requirement behind a screen (OPEN-016) | assumed: out for now → OPEN-016 |
| 2026-12-26 | Gate 1: run /vbench:review-usecase UC-001 first? | yes | assumed: no (nobody to approve a review run; offered, not run) |
| 2026-12-26 | Approve UC-001? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve UC-001? | yes | yes (the user, 2026-12-26: "approve all when it's done") |
