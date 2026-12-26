---
id: UC-003
uid: 01a2affb-8523-788e-924d-08a7ed12b0ba
type: usecase
title: Route train
level: user-goal
actor: Dispatcher
secondary_actors: [OnboardComputer, TracksideEquipment, NeighbouringOperatorSystem]
contexts: [routing, railway, train-tracking]
concepts: [Route, RouteStep, SectionReservation, Router, TrafficPlan, PlannedPath, TrackSection, Train, OnboardComputer, TracksideEquipment, RouteIssued, TrackSectionClosed, PositionDetermined, NeighbouringOperatorSystem]
extends:
needs: [UC-001]
requirement: [REQ-001]
realises: [FR-003, FR-004, FR-005, FR-006, NFR-009, NFR-005, NFR-006]
status: approved
---

# UC-003: Route train

## Goal

The train has an issued route to its destination, over sections no other train holds at the same time, known to the train and to the trackside equipment.

**Trigger:** A train is due to run, and the dispatcher asks for its route.

## Preconditions

- The dispatcher is signed in, with their region.
- The train is tracked (UC-001), so its position is known.

## Analysis

A route is made of route steps; drawing it reserves each section's time; approving it issues it. Diagrams: [analysis class diagram](diagrams/uc-003-analysis-class.puml) · [robustness](diagrams/uc-003-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `drawRoute(train, destination)` | 1 | the train is in the dispatcher's region | a Route is made, `proposed`, with its RouteSteps; each step's section has a slot in its SectionReservation (RULE-001); no step uses an unavailable section (RULE-004); the planned path is followed where there is one (RULE-002) | AC-003-01, AC-003-02, AC-003-03, AC-003-07, AC-003-08, AC-003-11, AC-003-13 |
| `approveRoute(route)` | 4 | the route is `proposed` | the route is `issued`; it is sent to the train and the trackside equipment (RULE-003); route.issued is sent | AC-003-04, AC-003-06, AC-003-12 |
| `rejectRoute(route)` | 4a | the route is `proposed` | the route is `rejected`; its slots are released | AC-003-05 |
| `sectionClosed(section)` | *a | an issued route uses the section | a new Route is proposed from the train's position avoiding the section; on its approval the old one is `superseded` and its unused slots released | AC-003-09 |
| `positionDetermined(train, fix)` | 6 | the train has an issued route | if the fix is at the destination, the route is `completed` and its slots released | AC-003-10 |

## Design

Placed in the routing hexagon, behind the console's routing screen; events come in from railway and train-tracking. Diagrams: [design sequence](diagrams/uc-003-design-sequence.puml) · [design class diagram](diagrams/uc-003-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the dispatcher's operations | RouteTrainService | application | controller | it is the use case |
| check the dispatcher may route this train | RouteTrainService | application | mechanism: who may do what | decided once |
| draw up the steps | Router | domain | pure fabrication | it reads the network, the plan and the reservations, and belongs to none |
| make the route | Router | domain | creator | it has all the facts the route needs |
| hold each section's time (RULE-001) | SectionReservation | domain | information expert | it holds that section's slots |
| move the route through its states | Route | domain | information expert | it holds its status |
| know sections and their status | `routing.Network` | port | protected variations | railway owns them |
| find the planned path | `routing.Plans` | port | mechanism: keeping | decided once |
| save routes and reservations | `routing.Routes`, `routing.Reservations` | port | mechanism: keeping | one save per aggregate |
| send the route to the train | `routing.TrainLink` | port | mechanism: train radio link | decided once |
| send the route to the trackside | `routing.TracksideLink` | port | indirection | existing equipment, its own protocol |
| announce route.issued | `routing.Events` | port | mechanism: events | decided once |
| report a refusal | RouteTrainService | application | mechanism: refusals | decided once |

### Placed in the hexagon

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1, 4 the routing screen | driving adapter | `routing.RouteTrains` | `api/routing`, behind the `console` |
| 2, 3 draw and hold | core | `routing.Network`, `routing.Plans`, `routing.Reservations` | `railway/client`, `store/postgres` |
| 5 issue | core | `routing.TrainLink`, `routing.TracksideLink`, `routing.Events` | `radio/train`, `trackside/routes`, `events/broker` (not chosen) |
| 6 arrival | driving adapter | `routing.OnPositionDetermined` | `events/consumer` (not chosen) |
| *a section closed | driving adapter | `routing.OnSectionClosed` | `events/consumer` (not chosen) |

### Phases

| Phase | What happens | Context | State after |
|---|---|---|---|
| 1. Propose | the route is drawn and its sections held | routing | `proposed` |
| 2A. Issue | the dispatcher approves; the route is sent and announced | routing | `issued` |
| 2B. Reject | the dispatcher rejects; the sections are released | routing | `rejected` |
| 3. Complete | the train reaches its destination; the sections are released | routing, from train-tracking | `completed` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | each SectionReservation for one save while its slot is added (a version number); a proposed route holds its slots until approved or rejected (how long it may wait: OPEN-017) |
| What else runs at the same time? | another dispatcher routing a train over the same section: the reservation's one-save rule lets only one slot in (RULE-001); a section closing (*a) while a route is proposed; UC-005 reads route.issued; UC-002 may make a new plan active |
| How consistent is it? | routes and reservations are separate aggregates in one service: the route is saved after all its slots are held, and slots are released if it fails; others learn by event |
| What if a part crashes mid-way? | slots held for a route that was never saved are released by a sweep of proposed routes with no route row; an issued route whose sending failed is sent again |
| What does the actor see while waiting? | the proposed route, within 1 s (NFR-009); after approval, whether the train confirmed it |
| What does it cost? | one reservation save per section of the route |
| Pattern and decision | Transactional Outbox for route.issued; no ADR yet (radio and trackside open) |

## Main success scenario

1. The dispatcher asks for a route for a train due to run, from its origin to its destination.
2. The system draws up a route: the track sections in order with the time the train is to enter each, following the train's planned path where the region's active plan has one (RULE-002), over available sections (RULE-004) free for those times (RULE-001).
3. The system holds those sections for the train and shows the proposed route.
4. The dispatcher approves the route.
5. The system issues the route: it sends it to the train's onboard computer and to the trackside equipment along it (RULE-003), and announces it.
6. When the train's position reaches the destination, the system completes the route and releases its sections.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-003-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [Route lifecycle](../../ontology/routing/diagrams/route-states.puml) · [this use case's state view](diagrams/uc-003-state.puml)

```mermaid
flowchart TD
  S1["1. ask for a route"] --> S2
  S2["2. draw it up"] --> S3
  S3["3. hold and show"] --> S4
  S4["4. approve"] --> S5
  S5["5. issue and announce"] --> S6
  S6["6. complete on arrival"]
  S1 -- "1a. another region" --> E1a["refused"]
  S2 -- "2a. no free path" --> E2a["nothing held"]
  S2 -- "2b. no active plan" --> E2b["drawn from the network"]
  S4 -- "4a. rejected" --> E4a["sections released"]
  S5 -- "5a. train does not confirm" --> E5a["dispatcher told"]
```

## Extensions

- **1a.** The train is not in the dispatcher's region: the system refuses with "You cannot do this for that region."
- **2a.** No path of free, available sections reaches the destination: the system says "No free route to the destination now." and holds nothing.
- **2b.** The region has no active traffic plan, or it has no path for this train: the system draws the route from the network and reservations alone.
- **4a.** The dispatcher rejects the route: the system marks it rejected and releases its sections.
- **4b.** The route is already issued or rejected when approved: the system refuses with "This route is already issued." or "This route was rejected; draw up a new one."; the route stays as it was.
- **5a.** The train's onboard computer does not confirm the route: the system tells the dispatcher "IC 101 has not confirmed its route." and keeps sending it; the sections stay held (how long to wait: OPEN-017).

### At any step

- **\*a.** A track section on the issued route becomes unavailable: the system proposes a new route from the train's position that avoids it (FR-006), and the use case goes on at step 3; on approval the old route is superseded and its unused sections released.
- **\*b.** The dispatcher's session ends: a proposed route stays proposed and is shown again after signing in.
- **\*c.** The dispatcher approves twice: the second has no further effect.
- **\*d.** The route reaches the boundary with a neighbouring operator: the system hands the train over to that operator's system with its identity, position, speed and route, in the format agreed with that operator (NFR-005, OPEN-005).

## Postconditions

- On success: the train's route is issued, known to the train and the trackside, and each of its sections is held for it alone at its times; on arrival the route is completed and released.
- On any failure: no section is held for a route that was not proposed; a rejected or superseded route holds nothing it no longer needs.

## Business rules

- RULE-001: no overlapping reservations
- RULE-002: a route follows its plan
- RULE-003: only approved routes are sent
- RULE-004: no unavailable section in a route

## Acceptance criteria

In [UC-003.feature](UC-003.feature).

## Examples judged

| Example (from its request) | Verdict | Became |
|---|---|---|
| A train's route crosses a junction already reserved for another train at that time | adopted | AC-003-03 |
| A section on an issued route is closed by a failed switch | adopted | AC-003-09 |
| A train runs with no traffic plan for its region | adopted | AC-003-07 |

## Open questions

- OPEN-017: how long a proposed route may hold its sections, and how long to wait for a train to confirm a route
- OPEN-016: what makes a section unavailable

## Asked

As VBench's asked reference says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | When a section closes, is the new route issued at once, or proposed for approval? | proposed for the dispatcher's approval | assumed: proposed for approval (RULE-003) |
| 2026-12-26 | Can a dispatcher find routes by train and by status? | yes, in the region picture (UC-004) | assumed: yes, UC-004 shows each train's route |
| 2026-12-26 | Gate 1: run /vbench:review-usecase UC-003 first? | yes | assumed: no (nobody to approve a review run; offered, not run) |
| 2026-12-26 | Approve UC-003? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve UC-003? | yes | yes (the user, 2026-12-26: "approve all when it's done") |
