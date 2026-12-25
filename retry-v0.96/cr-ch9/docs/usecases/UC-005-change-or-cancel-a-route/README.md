---
id: UC-005
uid: 01a2ac4d-36d5-74cc-b327-085039919ac5
type: usecase
title: Change or cancel a train's route
level: user-goal
actor: Dispatcher
secondary_actors: [Train engineer, OnboardComputer, Interlocking]
contexts: [planning, network]
concepts: [TrainRoute, RouteSection, TrackSection, Region, OnboardComputer, RouteIssued]
extends: 
needs: [UC-004]
requirement: [REQ-002, REQ-012]
realises: [FR-009, FR-010, FR-018]
status: approved
---

# UC-005: Change or cancel a train's route

## Goal

A train's remaining route is replaced by a checked new one, acknowledged in the cab, or a route not yet started is cancelled.

**Trigger:** The traffic situation changes: a section closes (UC-006 lists the trains routed over it), a train is late, a failure prediction calls for a depot (UC-011), or the train no longer runs.

## Preconditions

- The dispatcher controls the region (RULE-004).
- The train has an Issued or Active route (UC-004).

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-005-analysis-class.puml) · [robustness](diagrams/uc-005-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `changeRoute(routeId, sections)` | 3-4 | the route is Issued or Active; the dispatcher controls the region | a new route is Issued and sent onboard; the old route stays Active | AC-005-01, AC-005-03 |
| `acknowledgeRoute(routeId)` | 5-6 | the new route is Issued | the new route is Active; the old is Replaced; the old claims are released; new sections requested | AC-005-02 |
| `cancelRoute(routeId)` | 1a | the route is Issued and not started | the route is Cancelled; its claims released; the cab told | AC-005-04, AC-005-05 |

## Design

The classes that do the work, each in the core, a port or an adapter of the planning hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-005-design-sequence.puml) · [design class diagram](diagrams/uc-005-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive change, acknowledge and cancel | RouteTrainService | application | controller | it is the use case |
| make the replacing route | TrainRoute | domain | creator | a route makes its successor from its remaining sections |
| check the new route | RouteChecker | domain | information expert | RULE-002 |
| replace or cancel by state | TrainRoute | domain | information expert | it holds its state (RULE-003) |
| check control | `network.Control` | port | mechanism: region control | decided once |
| send to the cab | `planning.Onboard` | port | protected variations | onboard protocol |
| set new sections | `planning.Interlocking` | port | protected variations | existing equipment |
| refuse a stale change | TrainRoute | domain | mechanism: two edits at once | decided once |
| keep the routes | `planning.RouteStore` | port | mechanism: keeping | decided once |
| report refusals | RouteTrainService | application | mechanism: refusals | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1-4 change | core | `planning.RouteTrain`, `planning.RouteStore`, `network.Control` | `console/dispatcher`, `store`, `network-client` |
| 5-6 acknowledge, set | core | `planning.Onboard`, `planning.Interlocking` | `cab/route-ack`, `onboard-link`, `interlocking-link` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | The new route's sections are claimed from issue; the old route keeps its claims until the new one is acknowledged, so the train always has a route. Both are released on 5a or 6a as appropriate. |
| What else runs at the same time? | The train keeps moving (UC-001) while the change waits for acknowledgement: 6a covers passing the junction. Protection (UC-008) predicts on the old route until the new one is Active, never on a half-replaced route. A section closure (UC-006) can make the new route infeasible while it is checked; the check reads the section's version. Another dispatcher after a handover (UC-007) may also try to change it (*b). |
| How consistent is it? | One transaction swaps the old and the new route and their claims. |
| What if a part crashes mid-way? | The old route stays Active until the swap commits; the standby holds both. |
| What does the actor see while waiting? | The new route as Issued beside the old one, Active. |
| What does it cost? | Two routes' claims held for up to 60 seconds. |
| Pattern and decision | none |

## Main success scenario

1. The dispatcher picks the train and chooses to change its route.
2. The system shows the remaining sections from the train's current position.
3. The dispatcher edits the remaining sections and times and submits the change.
4. The system checks the new route as a new route (RULE-002, RULE-012) and issues it to the cab, keeping the old one active.
5. The cab shows the new route and sounds a tone; the train engineer presses the acknowledge key.
6. The system makes the new route Active and the old one Replaced, releases the old claims, and asks the interlocking to set the new sections ahead.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-005-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [TrainRoute lifecycle](../../ontology/planning/diagrams/train-route-states.puml) · [this use case's view of TrainRoute](diagrams/uc-005-state.puml) · [cab modes](../UC-009-order-a-train/diagrams/uc-009-cab-modes.puml)

```mermaid
flowchart TD
  S1["1. Choose change"] --> S2
  S2["2. Show remaining sections"] --> S3
  S3["3. Edit and submit"] --> S4
  S4["4. Check; issue the new route"] --> S5
  S5["5. Engineer acknowledges"] --> S6
  S6["6. New Active, old Replaced"]
  S1 -- "1a. cancel instead" --> E1a["the system marks it Cancelled, releases its clai…"]
  S1 -- "1b. cancel a running route" --> E1b["the system refuses: "The train is running"]
  S4 -- "4a. section not available" --> E4a["the system refuses, naming it"]
  S5 -- "5a. no acknowledgement" --> E5a["the system tells the dispatcher"]
  S6 -- "6a. too late" --> E6a["the system tells the dispatcher "T101 has passed…"]
```

## Extensions

- **1a.** The dispatcher chooses to cancel a route the train has not started: the system marks it Cancelled, releases its claims and tells the cab; the route ends here.
- **1b.** The dispatcher tries to cancel a route the train is running on: the system refuses: "The train is running; change its route instead".
- **4a.** A new section is not available: the system refuses, naming it; the old route stays Active and unchanged.
- **5a.** The engineer does not acknowledge within 60 seconds: the system tells the dispatcher; the old route stays Active; the new one is dropped.
- **6a.** The train has already passed the point where the routes part: the system tells the dispatcher "T101 has passed the junction; the change cannot apply"; the old route stays Active.

### At any step

- **\*a.** The route was Completed meanwhile: the system refuses: "This route is finished".
- **\*b.** Another dispatcher changes the same route at once: the second change is refused: "This route was changed by someone else; reload it".

## Postconditions

- On success: the train runs on the new route, acknowledged; the old one is Replaced and its claims released; or the unstarted route is Cancelled.
- On any failure: the old route is still Active and unchanged; nothing is set for a refused change.

## Business rules

- RULE-002: the new route is feasible.
- RULE-003: the change takes effect only when the engineer acknowledges.
- RULE-004: only the controlling dispatcher changes or cancels.
- RULE-012: a closed section takes no route.

## Acceptance criteria

In [UC-005.feature](UC-005.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| A section closed: the dispatcher reroutes the trains listed (FR-018) | REQ-012 | adopted | AC-005-01 |

## Open questions

- OPEN-018: what the existing cab can show and which keys it has

## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Does the old route stay active until the new one is acknowledged? | yes: the train is never without a route | assumed: yes |
| 2026-12-25 | Can a running train's route be cancelled? | no: change it instead | assumed: no |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-005 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-005? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
