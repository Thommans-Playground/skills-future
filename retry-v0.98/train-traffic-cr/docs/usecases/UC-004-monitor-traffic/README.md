---
id: UC-004
uid: 01a2affb-8525-79f4-8008-1dc5aa2a9898
type: usecase
title: Monitor traffic
level: user-goal
actor: Dispatcher
secondary_actors: []
contexts: [traffic-monitoring, train-tracking, routing]
concepts: [Alert, DeviationTolerance, TrackedTrain, PositionFix, Route, PlannedPath, PositionDetermined, PositionLost, RouteIssued]
extends:
needs: [UC-001, UC-003]
requirement: [REQ-006, REQ-005]
realises: [FR-010, FR-011, FR-009, NFR-009, NFR-007]
status: approved
---

# UC-004: Monitor traffic

## Goal

The dispatcher sees every train in their region, where it is, how fast it goes and on what route, and is alerted at once when a train strays from its plan or is lost.

**Trigger:** The dispatcher opens the region picture; or a position, route, collision or health event arrives.

## Preconditions

- The dispatcher is signed in, with their region.

## Analysis

A read model of the region's trains is kept from events; alerts are raised and cleared from the same events. Diagrams: [analysis class diagram](diagrams/uc-004-analysis-class.puml) · [robustness](diagrams/uc-004-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `regionPicture(region)` | 1 | the dispatcher holds the region | nothing changes; every train of the region with its latest fix, tracking status and route is returned | AC-004-01, AC-004-06, AC-004-07 |
| `onEvent(event)` | 3 | an event from another hexagon | the region picture is brought up to date; an Alert is raised or cleared for an off-plan train (RULE-009), a lost train, a threatened collision, an out-of-range reading or a likely failure, for the dispatchers of the train's region (RULE-008) | AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-08 |
| `listAlerts(region)` | 5 | the dispatcher holds the region | nothing changes; the raised alerts of the region are returned | AC-004-02, AC-004-04 |

## Design

Placed in the traffic-monitoring hexagon; a read model fed by events, pushed to the console. Diagrams: [design sequence](diagrams/uc-004-design-sequence.puml) · [design class diagram](diagrams/uc-004-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the dispatcher's reads | MonitorTrafficService | application | controller | it is the use case |
| check the dispatcher may see this region | MonitorTrafficService | application | mechanism: who may do what | decided once |
| keep the region's trains for the screen | RegionPicture | domain | pure fabrication | a read model: the records are elsewhere |
| judge off-plan beyond the tolerance (RULE-009) | DeviationTolerance | domain | information expert | it holds the tolerance |
| raise and clear alerts | Alert | domain | creator | an alert is its own root |
| save alerts and the picture | `monitoring.Store` | port | mechanism: keeping | decided once |
| push to the region's consoles | `monitoring.ConsolePush` | port | indirection | the console's channel may change |
| drop an event seen before | MonitorTrafficService | application | mechanism: events | idempotent consumer |

### Placed in the hexagon

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1, 5 the console | driving adapter | `monitoring.RegionPicture`, `monitoring.Alerts` | `api/monitoring` |
| 3 events in | driving adapter | `monitoring.OnEvents` | `events/consumer` (not chosen) |
| 4 judge and alert | core | `monitoring.Store` | `store/postgres` |
| 4 push | core | `monitoring.ConsolePush` | `push/websocket` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | one train's row of the picture for one save; events for a train are handled in order (partitioned by train) |
| What else runs at the same time? | every other hexagon publishing; many dispatchers reading one region: reads take no locks and see the last saved picture |
| How consistent is it? | eventually: the picture lags the events by the broker's delay, inside the 1 s budget (hexagons page, Time budget) |
| What if a part crashes mid-way? | an event not yet acknowledged is delivered again and dropped if seen; an alert is saved before it is pushed, and the console reloads raised alerts on reconnect |
| What does the actor see while waiting? | the last picture, with the time of each train's fix, so a stale train shows as stale |
| What does it cost? | 200 trains at one fix a second: 200 small saves a second (load.md, assumed) |
| Pattern and decision | Read Model; Observer through the broker; Idempotent Consumer |

## Main success scenario

1. The dispatcher opens the picture of their region.
2. The system shows every train in the region with its position, speed, tracking status and route.
3. A train's position is determined (UC-001).
4. The system updates the train on the picture and compares its position with its route's planned time there.
5. The train is within the tolerance of its plan; the picture shows it on time.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-004-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [Alert lifecycle](../../ontology/traffic-monitoring/diagrams/alert-states.puml) · [this use case's state view](diagrams/uc-004-state.puml)

```mermaid
flowchart TD
  S1["1. open the region"] --> S2
  S2["2. show its trains"] --> S3
  S3["3. position arrives"] --> S4
  S4["4. update and compare"] --> S5
  S5["5. on plan"]
  S1 -- "1a. another region" --> E1a["refused"]
  S5 -- "5a. off plan" --> E5a["alert raised"]
  S5 -- "5b. back on plan" --> E5b["alert cleared"]
  S3 -- "3a. position lost" --> E3a["alert raised"]
```

## Extensions

- **1a.** The region is not the dispatcher's own: the system refuses with "You cannot do this for that region."
- **3a.** The train's position is lost (UC-001 *a): the system shows its last fix as lost and raises an alert "IC 101: position lost" for the region's dispatchers (FR-009).
- **5a.** The train is further from its planned position, or later, than the tolerance (RULE-009): the system raises an alert "IC 101 is off its plan" for the dispatchers of the train's region (RULE-008).
- **5b.** An off-plan or lost train is back within the tolerance, or tracked again: the system clears its alert.

### At any step

- **\*a.** A collision threat, an out-of-range reading or a likely failure is announced (UC-005, UC-006, UC-007): the system raises an alert for the train's region and pushes it to its dispatchers' consoles; it clears it when the cause ends.
- **\*b.** The same event arrives twice: the second has no effect.
- **\*c.** The console loses its connection: on reconnecting it reloads the picture and the raised alerts.

## Postconditions

- On success: the dispatcher's picture shows each train of the region as last known, and every raised alert for the region.
- On any failure: the picture keeps the last saved state of each train; no alert is lost.

## Business rules

- RULE-008: alerts go to the train's region
- RULE-009: off plan beyond the tolerance

## Acceptance criteria

In [UC-004.feature](UC-004.feature).

## Examples judged

| Example (from its request) | Verdict | Became |
|---|---|---|
| A train runs 3 minutes late on its plan | adopted, with the tolerance open (OPEN-013) | AC-004-02 |

## Open questions

- OPEN-013: the off-plan tolerance

## Asked

As VBench's asked reference says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Can a dispatcher acknowledge an alert, or does it clear only when its cause ends? | clears only when its cause ends | assumed: clears when its cause ends; acknowledgement out for now |
| 2026-12-26 | Can the dispatcher filter the picture by tracking status and list alerts by kind? | yes | assumed: yes |
| 2026-12-26 | Gate 1: run /vbench:review-usecase UC-004 first? | yes | assumed: no (nobody to approve a review run; offered, not run) |
| 2026-12-26 | Approve UC-004? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve UC-004? | yes | yes (the user, 2026-12-26: "approve all when it's done") |
