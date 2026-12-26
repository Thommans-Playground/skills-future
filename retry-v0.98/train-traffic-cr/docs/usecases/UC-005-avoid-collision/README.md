---
id: UC-005
uid: 01a2affb-8527-7482-bbc3-dd999368cff3
type: usecase
title: Avoid collision
level: system-step
actor: none
secondary_actors: [Dispatcher, OnboardComputer]
contexts: [collision-avoidance, train-tracking, routing, railway]
concepts: [ThreatenedCollision, SafeSeparation, BrakeCommand, StopOrder, CollisionDetector, CollisionThreatened, CollisionResolved, TrackedTrain, PositionFix, Route, Train, OnboardComputer]
extends:
needs: [UC-001, UC-003]
requirement: [REQ-007]
realises: [FR-012, FR-013, FR-014, FR-015, NFR-011, NFR-003, NFR-008]
status: approved
---

# UC-005: Avoid collision

## Goal

No two trains come closer than their safe separation: a threat is seen within a second, both dispatchers and both drivers are told, and a train that reaches its braking point is braked automatically.

**Trigger:** A train's position is determined or lost, or a route is issued (events from UC-001 and UC-003).

## Preconditions

- Both trains are tracked, or one is lost and is assumed anywhere it could be (RULE-012).
- Each train's braking figures are known (OPEN-015).

## Analysis

The detector compares pairs of trains against their safe separation; a threatened collision records what was done. Diagrams: [analysis class diagram](diagrams/uc-005-analysis-class.puml) · [robustness](diagrams/uc-005-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `trainMoved(event)` | 1 | a position or route event | if two trains will come within their safe separation (RULE-010), a ThreatenedCollision is `detected`, both regions' dispatchers and both drivers are alerted, and collision.threatened is sent; if a train is at its braking point, a BrakeCommand is sent and it is `braking` (RULE-011); once separation is restored it is `resolved` | AC-005-01, AC-005-02, AC-005-03, AC-005-05, AC-005-06, AC-005-07, AC-005-09 |
| `orderStop(collision, train)` | 5 | the collision is `detected` or `braking`, the train is in it, the dispatcher holds either train's region | a StopOrder is sent to the train | AC-005-04, AC-005-08 |
| `cancelBrake(collision)` | 5b | the collision is `braking` | refused (RULE-011); nothing changes | AC-005-08 |

## Design

Placed in the collision-avoidance hexagon; fed by position and route events; it brakes through the train radio. Diagrams: [design sequence](diagrams/uc-005-design-sequence.puml) · [design class diagram](diagrams/uc-005-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive events and the dispatcher's stop | AvoidCollisionService | application | controller | it is the use case |
| find pairs that will breach separation (RULE-010, RULE-012) | CollisionDetector | domain | pure fabrication | it reads both trains' positions, routes and braking figures |
| know the safe separation of a pair | SafeSeparation | domain | information expert | it holds the margin and braking figures |
| move through detected, braking, resolved | ThreatenedCollision | domain | information expert | it holds its state and the commands sent |
| refuse to cancel a brake (RULE-011) | ThreatenedCollision | domain | information expert | it holds its state |
| know geometry and braking figures | `collision.Network` | port | protected variations | railway owns them; cached |
| send brake commands, stop orders, driver alerts | `collision.TrainLink` | port | mechanism: train radio link | decided once |
| save the threatened collision | `collision.Store` | port | mechanism: keeping | decided once |
| announce threatened and resolved | `collision.Events` | port | mechanism: events | decided once |
| check the dispatcher may stop this train | AvoidCollisionService | application | mechanism: who may do what | decided once |
| run on two computers; one failing does not stop it | AvoidCollisionService | application | mechanism: redundancy | NFR-008, decided once |

### Placed in the hexagon

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1 events in | driving adapter | `collision.OnTrainMoved` | `events/consumer` (not chosen) |
| 2, 3 detect | core | `collision.Network`, `collision.Store` | `railway/client`, `store/postgres` |
| 3, 4 alert and brake | core | `collision.TrainLink`, `collision.Events` | `radio/train`, `events/broker` (not chosen) |
| 5 the dispatcher's stop | driving adapter | `collision.Intervene` | `api/collision` |

### Phases

| Phase | What happens | Context | State after |
|---|---|---|---|
| 1. Detect | separation will be breached; dispatchers and drivers alerted | collision-avoidance, traffic-monitoring | `detected` |
| 2. Brake | a train reached its braking point; brake command sent | collision-avoidance | `braking` |
| 3. Resolve | the trains are apart or stopped | collision-avoidance | `resolved` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | the ThreatenedCollision row for one save; the pair of trains is the partition key so two detectors never race on one pair |
| What else runs at the same time? | new positions of both trains while braking; a dispatcher's stop order; a new route (UC-003) that separates them; the redundant second detector, which takes over if the first fails (NFR-008) |
| How consistent is it? | the brake command is sent before the save is acknowledged to anyone: safety first, the record follows; resent if not confirmed |
| What if a part crashes mid-way? | the second computer takes over and re-evaluates every pair from the latest positions within the 1 s budget; a lost train is assumed anywhere it could be (RULE-012); fail-safe means brake (NFR-003) |
| What does the actor see while waiting? | the alert within 1 s, with both trains and the distance |
| What does it cost? | pairs are checked only for trains on neighbouring sections, not all 200 by 200 |
| Pattern and decision | Cyclic check per position event within the time budget; no ADR yet (radio, redundancy open) |

## Main success scenario

1. A train's position is determined (UC-001).
2. The system works out whether this train and any other will come closer than their safe separation, from their positions, speeds, routes and braking figures (RULE-010).
3. The trains will breach their separation: the system records a threatened collision and, within a second of the position, alerts the dispatchers of both trains' regions and both drivers.
4. A train reaches its braking point: the system sends it a brake command (RULE-011).
5. The trains are stopped or apart beyond their safe separation: the system resolves the threatened collision and clears its alerts.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-005-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [ThreatenedCollision lifecycle](../../ontology/collision-avoidance/diagrams/threatened-collision-states.puml) · [this use case's state view](diagrams/uc-005-state.puml)

```mermaid
flowchart TD
  S1["1. position arrives"] --> S2
  S2["2. work out separation"] --> S3
  S3["3. record, alert both"] --> S4
  S4["4. brake at braking point"] --> S5
  S5["5. resolve"]
  S2 -- "2a. no threat" --> E2a["nothing"]
  S3 -- "3a. a train is lost" --> E3a["assume the worst"]
  S4 -- "4a. separation restored first" --> E4a["resolved"]
  S4 -- "4b. brake not confirmed" --> E4b["resent, dispatcher told"]
```

## Extensions

- **2a.** No two trains will breach their separation: nothing happens.
- **3a.** One train's position is lost: the system assumes it could be anywhere it could have reached since its last fix (RULE-012) and judges separation from that.
- **4a.** Separation is restored before any train reaches its braking point (a stop order or a new route): the system resolves the threatened collision; no brake command is sent.
- **4b.** The train does not confirm the brake command: the system sends it again and tells the dispatchers "IC 101 has not confirmed its brake command."

### At any step

- **\*a.** A dispatcher orders one of the trains to stop: the system sends the train a stop order (FR-015).
- **\*b.** A dispatcher tries to cancel a brake command: the system refuses with "Automatic braking stays on until the collision is resolved." (RULE-011).
- **\*c.** The computer running the detector fails: the second takes over and goes on (NFR-008); if neither can judge separation, trains are braked (NFR-003).
- **\*d.** A dispatcher tries to stop a train not in this collision or outside both regions: the system refuses.

## Postconditions

- On success: no two trains are within their safe separation; every intervention is recorded with the threatened collision.
- On any failure: the system brakes (fail-safe, NFR-003) rather than let trains run unjudged.

## Business rules

- RULE-010: safe separation
- RULE-011: automatic braking stands
- RULE-012: a lost train is assumed anywhere it could be

## Acceptance criteria

In [UC-005.feature](UC-005.feature).

## Examples judged

| Example (from its request) | Verdict | Became |
|---|---|---|
| Two trains on one section closing at 100 mph | adopted | AC-005-01 |
| A following train catches up a slower one | adopted | AC-005-02 |

## Open questions

- OPEN-015: the safety margin and each train's braking figures
- OPEN-001: which safety standards apply

## Asked

As VBench's asked reference says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | May a dispatcher cancel an automatic brake? | no, it stands until resolved | assumed: no (RULE-011) |
| 2026-12-26 | Does a dispatcher's stop order need the collision to exist first? | yes, from the collision's alert | assumed: yes; a general stop order is out for now |
| 2026-12-26 | Gate 1: run /vbench:review-usecase UC-005 first? | yes | assumed: no (nobody to approve a review run; offered, not run) |
| 2026-12-26 | Approve UC-005? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve UC-005? | yes | yes (the user, 2026-12-26: "approve all when it's done") |
