---
id: UC-004
uid: 01a2ac4d-36d2-763e-b08a-6f17839c206f
type: usecase
title: Route a train
level: user-goal
actor: Dispatcher
secondary_actors: [Train engineer, OnboardComputer, Interlocking]
contexts: [planning, network, tracking]
concepts: [TrainRoute, RouteSection, PlannedService, TrafficPlan, TrackSection, Region, Train, Interlocking, OnboardComputer, RouteIssued]
extends: 
needs: [UC-001]
requirement: [REQ-002]
realises: [FR-006, FR-007, FR-008, FR-011, NFR-001, NFR-017]
status: approved
---

# UC-004: Route a train

## Goal

A train has a checked route, acknowledged in its cab, and the interlocking sets the sections ahead of it as it runs.

**Trigger:** A train is due to run in the dispatcher's region: its planned service starts, or it arrives from another region.

## Preconditions

- The dispatcher controls the region (RULE-004).
- The train is known to tracking (UC-001).

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-004-analysis-class.puml) · [robustness](diagrams/uc-004-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `drawUpRoute(trainId, serviceId?)` | 1-2 | the dispatcher controls the region | a Proposed route for the train exists, with sections and planned times | AC-004-01, AC-004-02 |
| `submitRoute(routeId, sections)` | 3-5 | the route is Proposed | the route is Issued with its sections claimed; it is sent onboard; RouteIssued sent | AC-004-03, AC-004-04, AC-004-05 |
| `acknowledgeRoute(routeId)` | 6-7 | the route is Issued | the route is Active; the interlocking is asked to set the first sections | AC-004-06 |
| `sectionSet(routeId, sectionId)` | 8 | the route is Active | the route section is marked set; the next sections are requested as the train advances | AC-004-08 |

## Design

The classes that do the work, each in the core, a port or an adapter of the planning hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-004-design-sequence.puml) · [design class diagram](diagrams/uc-004-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the routing operations | RouteTrainService | application | controller | it is the use case |
| make a route from a planned service | TrainRoute | domain | creator | a route is made from a service and holds its sections |
| decide whether a route is feasible | RouteChecker | domain | information expert | it compares sections with other routes' claims (RULE-002) |
| move the route through its states | TrainRoute | domain | information expert | it holds its state (RULE-003) |
| check the dispatcher controls the region | `network.Control` | port | mechanism: region control | decided once |
| know section states and connections | `network.Sections` | port | indirection | network owns them |
| send the route to the cab | `planning.Onboard` | port | protected variations | the onboard protocol may change (NFR-016) |
| ask the interlocking to set sections | `planning.Interlocking` | port | protected variations | existing equipment (CTX-004) |
| sign the commands | `onboard-link`, `interlocking-link` | driven adapter | mechanism: command authentication | decided once |
| keep the route | `planning.RouteStore` | port | mechanism: keeping | decided once |
| refuse a route and say why | RouteTrainService | application | mechanism: refusals | decided once |
| publish RouteIssued | `planning.Events` | port | mechanism: messaging | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1-4 draw up and check | core | `planning.RouteTrain`, `network.Control`, `network.Sections`, `planning.RouteStore` | `console/dispatcher`, `network-client`, `store` |
| 5 issue | core | `planning.Onboard`, `planning.Events` | `onboard-link`, `messaging` |
| 6 acknowledge | adapter | `planning.RouteTrain` | `cab/route-ack` |
| 7-8 set sections | core | `planning.Interlocking` | `interlocking-link` |

### Phases

| Phase | What happens | Context | State after |
|---|---|---|---|
| 1. Issue | checked and sent to the cab; sections claimed | planning | `Issued` |
| 2A. Acknowledged | the engineer acknowledges; sections set ahead as it runs | planning | `Active` |
| 2B. Not acknowledged | no acknowledgement in 60 s: the dispatcher is told; nothing set | planning | `Issued` |
| 3. Done | the train passes its last section | planning | `Completed` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | The route's sections are claimed for their time windows from the moment it is Issued, so no second route can take them (RULE-002). The claim is released when the route is Completed, Cancelled or Replaced. |
| What else runs at the same time? | Another dispatcher routing a train in a neighbouring region over a shared boundary section: the claim check and the claim are one transaction, so only one wins. A section closure (UC-006) may land while the route is checked: the check and the closure are ordered by the section's version; a route issued just before the closure is listed for rerouting (UC-005). Protection (UC-008) reads RouteIssued and must never see a route half-claimed: the route is published only after it is kept. Tracking (UC-001) moves the train while sections are requested. |
| How consistent is it? | One transaction for the route and its claims in planning; the cab and the interlocking are told after the save, and their answers move it on. |
| What if a part crashes mid-way? | An Issued route survives on the standby; an unanswered cab is retried (5a); an unacknowledged route sets nothing. |
| What does the actor see while waiting? | The route as Issued, then Active when acknowledged, and each section turning set. |
| What does it cost? | The check compares the route with every route claiming its sections; one message to the cab and one per section to the interlocking. |
| Pattern and decision | A timed hold of the claim until acknowledgement; OPEN-003 decides how far the system may command the interlocking. No ADR. |

## Main success scenario

1. The dispatcher picks the train and starts a route, from its planned service in the published plan where there is one.
2. The system proposes the sections from the service's origin to its destination, or to the region's boundary, with a planned time at each.
3. The dispatcher adjusts the route if needed and submits it.
4. The system checks that each section connects to the next, is in service, and is claimed by no other route at an overlapping time (RULE-002, RULE-012), and accepts the route within 1 second.
5. The system issues the route to the train's onboard computer and publishes RouteIssued.
6. The cab shows the route and sounds a tone; the train engineer presses the acknowledge key.
7. The system makes the route Active and asks the interlocking to set the first sections ahead of the train.
8. The interlocking confirms each section set; the system shows it as set on the display. As the train runs, the system asks for the next sections ahead, until the train passes the last one and the route is Completed.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-004-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [TrainRoute lifecycle](../../ontology/planning/diagrams/train-route-states.puml) · [this use case's view of TrainRoute](diagrams/uc-004-state.puml) · [cab modes](../UC-009-order-a-train/diagrams/uc-009-cab-modes.puml)

```mermaid
flowchart TD
  S1["1. Pick the train"] --> S2
  S2["2. Propose sections"] --> S3
  S3["3. Adjust and submit"] --> S4
  S4["4. Check: feasible, unclaimed"] --> S5
  S5["5. Issue onboard"] --> S6
  S6["6. Engineer acknowledges"] --> S7
  S7["7. Active; ask interlocking"] --> S8
  S8["8. Sections set as it runs"]
  S1 -- "1a. not in control" --> E1a["the system refuses: "You do not control this reg…"]
  S1 -- "1b. no planned service" --> E1b["the dispatcher draws the route section by sectio…"]
  S4 -- "4a. section not available" --> E4a["the system refuses the route, naming the section…"]
  S5 -- "5a. cab does not answer" --> E5a["the system retries for 10 seconds, then tells th…"]
  S6 -- "6a. no acknowledgement" --> E6a["the system tells the dispatcher "T101 has not ac…"]
  S8 -- "8a. interlocking refuses" --> E8a["the system shows the section as not set and aler…"]
```

## Extensions

- **1a.** The dispatcher does not control the train's region: the system refuses: "You do not control this region".
- **1b.** The train has no planned service: the dispatcher draws the route section by section from the map.
- **4a.** A section is not connected to the next, is out of service, or is claimed by another route at an overlapping time: the system refuses the route, naming the section and why; the route stays Proposed for the dispatcher to change.
- **5a.** The onboard computer does not answer: the system retries for 10 seconds, then tells the dispatcher "T101 did not receive its route"; the route stays Issued and nothing is set.
- **6a.** The engineer does not acknowledge within 60 seconds: the system tells the dispatcher "T101 has not acknowledged its route"; no section is set for it.
- **8a.** The interlocking refuses or does not confirm a section within 10 seconds: the system shows the section as not set and alerts the dispatcher; the train has no authority onto it, and the onboard protection stops it short (CTX-004).

### At any step

- **\*a.** The dispatcher submits the same route twice: the second submission has no further effect.
- **\*b.** A command to the cab or the interlocking fails its authentication check: the device refuses it; the system logs it and alerts the dispatcher (RULE-011).
- **\*c.** Control of the region passes to another dispatcher mid-route (UC-007): the route stays; further changes are the new controller's.

## Postconditions

- On success: the train's route is Active, acknowledged in the cab, its sections claimed, and the interlocking sets each section ahead as it runs.
- On any failure: no section is claimed or set for a refused route; an issued but unacknowledged route sets nothing.

## Business rules

- RULE-002: a route is feasible before it is issued.
- RULE-003: a route becomes active only when the engineer acknowledges.
- RULE-004: only the controlling dispatcher routes.
- RULE-011: commands to the cab and interlocking are authenticated.
- RULE-012: a closed section takes no route.

## Acceptance criteria

In [UC-004.feature](UC-004.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| A dispatcher submits the same route twice | REQ-002 | adopted | AC-004-10 |
| The engineer does not acknowledge a route | REQ-002 | adopted | AC-004-07 |
| A route ends at the region's boundary | REQ-002 | adopted | AC-004-02 |

## Open questions

- OPEN-003: what the system may command, and who holds the final safety authority
- OPEN-018: what the existing cab can show and which keys it has
- OPEN-011: how many sections a route may hold

## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | How long may a route wait for the engineer's acknowledgement? | 60 s, then tell the dispatcher | assumed: 60 s |
| 2026-12-25 | Find by what you set: can a dispatcher list routes by train or by section? | yes, by train from the display (UC-002) | assumed: by train only |
| 2026-12-25 | What if the interlocking refuses a section? | show it not set and alert; onboard protection stops the train short | assumed: show not set, alert |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-004 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-004? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
