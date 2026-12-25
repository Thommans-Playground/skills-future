---
id: UC-001
uid: 01a2ac44-481d-7087-88cb-4c51947346fc
type: usecase
title: Track train positions
level: system-step
actor: none
secondary_actors: [NavstarGps, OnboardComputer, WaysideDetector]
contexts: [tracking, network]
concepts: [Train, TrainPosition, PositionFix, TrackSection, NavstarGps, OnboardComputer, WaysideDetector, PositionUpdated, TrainWentSilent]
extends: 
needs: []
requirement: [REQ-003]
realises: [FR-012, FR-013, FR-029, NFR-002, NFR-011, NFR-012, NFR-013, NFR-015, NFR-017]
status: approved
---

# UC-001: Track train positions

## Goal

Every running train has one current position and speed, with its accuracy, that every other part of the system can trust.

**Trigger:** A position fix arrives from Navstar GPS, a train's odometry or a wayside detector; and, for silence, the watchdog timer's tick every second. No actor starts it.

## Preconditions

- The train is known to tracking: a route was issued to it (UC-004) or a neighbour's train was accepted (UC-013).
- The network's track sections are loaded.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-001-analysis-class.puml) · [robustness](diagrams/uc-001-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `reportFix(trainId, source, value, at, accuracy)` | 1 | the train is known; the fix passed authentication | the train's fix for that source is replaced; its position and speed are the fused ones, with accuracy and degraded mark; its reporting state is Reporting or Degraded; PositionUpdated sent | AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-08, AC-001-09, AC-001-10, AC-001-11 |
| `checkSilence(now)` | *a | none | each train with no position within its staleness limit is Silent; TrainWentSilent sent for each | AC-001-06 |

## Design

The classes that do the work, each in the core, a port or an adapter of the tracking hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-001-design-sequence.puml) · [design class diagram](diagrams/uc-001-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive reportFix and checkSilence | ReportFixService | application | controller | it is the use case |
| fuse the latest fixes into one position with an accuracy | PositionFusion | domain | information expert | it holds the fusion weights and the accuracy rule (RULE-005) |
| keep the latest fix per source, the position and the reporting state | Train | domain | information expert | it holds its fixes and state; the service only asks it |
| find the section and offset for a location | `network.Sections` | port | indirection | network owns the sections |
| keep the train | `tracking.TrainStore` | port | mechanism: keeping | decided once |
| publish PositionUpdated and TrainWentSilent | `tracking.Events` | port | mechanism: messaging | decided once |
| stamp each fix with the time | `Clock` | port | mechanism: the time | one clock |
| read each device and turn its message into a fix | `gps-receiver`, `detector-link`, `onboard-link` | driving adapter | mechanism: device acquisition | one adapter per device (NFR-016) |
| refuse a forged device message | `detector-link`, `onboard-link` | driving adapter | mechanism: command authentication | decided once |
| survive a node failure | `node-agent` | driven adapter | mechanism: redundancy | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1 receive a fix | adapter | `tracking.ReportFix` | `gps-receiver`, `detector-link`, `onboard-link` |
| 2-5 fuse, place, keep | core | `tracking.TrainStore`, `network.Sections`, `Clock` | `store`, `network-client`, `gps-time` |
| 6 publish | core | `tracking.Events` | `messaging` |
| *a silence | core | `tracking.Watchdog` | `timer` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing is locked: each train is one aggregate changed by one fix at a time, in time order; the store refuses a write older than the one it holds. |
| What else runs at the same time? | Fixes for the same train from three sources arrive at once: they are applied one at a time per train, in time order (1b). The watchdog (*a) runs beside them: a fix arriving as a train goes Silent moves it back at once. Protection's prediction (UC-008), the regional display (UC-002), train health's prediction (UC-011) and interchange's boundary watch (UC-013) read positions while they change: each sees only a whole PositionUpdated, never a half-fused position. A node failover (UC-014) can strike mid-fix: the next fix replaces a lost one. |
| How consistent is it? | One transaction per train inside tracking; the other contexts are eventually consistent through PositionUpdated, within the one-second budget (NFR-002). |
| What if a part crashes mid-way? | The standby holds every kept position; a fix not yet kept is superseded by the next one within a second. |
| What does the actor see while waiting? | No actor. Dispatchers see the result in UC-002. |
| What does it cost? | The highest message rate in the system: every train, up to three sources, every second; the count of trains is unknown (OPEN-007). |
| Pattern and decision | Publish-subscribe for PositionUpdated; an anti-corruption adapter per device. No ADR: the middleware is a Choice still open. |

## Main success scenario

1. A device adapter receives a fix for a train (a GPS fix, an odometry distance and speed, or a detector passage), checks its authentication, and hands it to the system with its source, time and accuracy.
2. The system finds the train and its latest fixes from each source.
3. The system fuses the new fix with the train's other latest fixes into one position and speed, with an estimated accuracy.
4. The system places the position on a track section and an offset into it.
5. The system keeps the train's new position, not degraded, because its accuracy is within 10 yards (RULE-005).
6. The system publishes PositionUpdated, which protection, train health, interchange, planning and the regional display follow.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-001-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [Train lifecycle](../../ontology/tracking/diagrams/train-states.puml) · [this use case's view of Train](diagrams/uc-001-state.puml)

```mermaid
flowchart TD
  S1["1. Fix arrives, checked"] --> S2
  S2["2. Find the train"] --> S3
  S3["3. Fuse into one position"] --> S4
  S4["4. Place on a section"] --> S5
  S5["5. Keep, not degraded"] --> S6
  S6["6. Publish PositionUpdated"]
  S1 -- "1a. fails authentication" --> E1a["the system refuses it, logs it, and the train ke…"]
  S1 -- "1b. fix out of order" --> E1b["the system ignores it"]
  S2 -- "2a. unknown train" --> E2a["the system logs it and alerts the dispatcher con…"]
  S3 -- "3a. GPS lost" --> E3a["the system fuses odometry and detector passages …"]
  S3 -- "3b. GPS back" --> E3b["the train becomes Reporting"]
  S3 -- "3c. sources disagree" --> E3c["the system resets the odometry to the detector's…"]
  S4 -- "4a. off the network" --> E4a["the system keeps it marked degraded and alerts t…"]
```

## Extensions

- **1a.** The fix fails its authentication check: the system refuses it, logs it, and the train keeps its last position.
- **1b.** The fix is older than the train's latest position: the system ignores it.
- **2a.** The fix is for a train tracking does not know: the system logs it and alerts the dispatcher controlling the region where the fix places it.
- **3a.** GPS fixes for the train have stopped, as in a tunnel: the system fuses odometry and detector passages only, keeps the position marked degraded with its estimated accuracy, and the train becomes Degraded.
- **3b.** GPS fixes return and the fused accuracy is within 10 yards again: the train becomes Reporting.
- **3c.** The odometry and a detector passage disagree by more than their accuracies: the system resets the odometry to the detector's known point and marks the position degraded until GPS agrees.
- **4a.** The position lies on no track section: the system keeps it marked degraded and alerts the dispatcher controlling the nearest region.

### At any step

- **\*a.** The watchdog finds no position for a train within its staleness limit: the train becomes Silent and the system publishes TrainWentSilent, which protection acts on (UC-008, RULE-006). The next fix that arrives makes it Reporting or Degraded again.
- **\*b.** The active tracking node fails: its standby takes over with every position already kept (UC-014); a fix in flight is replaced by the next one within a second.

## Postconditions

- On success: the train's latest position, speed, accuracy and degraded mark are kept and published, at most one second old (NFR-002).
- On any failure: the train keeps its last kept position; no half-fused position is published.

## Business rules

- RULE-005: a position worse than 10 yards is degraded.
- RULE-006: a silent train fills its last section and braking distance (acted on in UC-008).
- RULE-011: every device message is authenticated.

## Acceptance criteria

In [UC-001.feature](UC-001.feature).

## Open questions

- OPEN-010: whether GPS plus own sources reach 10 yards at 250 mph and in tunnels
- OPEN-012: the rates of the time budget, and the staleness limit
- OPEN-007: how many trains

## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | What is the staleness limit before a train counts as silent? | 2 s, twice the position budget | assumed: 2 s, kept in OPEN-012 |
| 2026-12-25 | What if the fix is for an unknown train? | alert the dispatcher of that region | assumed: alert the dispatcher |
| 2026-12-25 | What if sources disagree? | reset odometry to the detector's known point, mark degraded | assumed: reset to the detector, degraded |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-001 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-001? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
