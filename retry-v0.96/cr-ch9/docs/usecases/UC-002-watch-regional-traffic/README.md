---
id: UC-002
uid: 01a2ac4d-36ca-74a0-9cbc-ca678ec4a105
type: usecase
title: Watch regional traffic
level: user-goal
actor: Dispatcher
secondary_actors: []
contexts: [tracking, network, planning]
concepts: [Train, TrainPosition, TrackSection, Region, TrainRoute, Conflict, MovementOrder, PositionUpdated, SectionClosed]
extends: 
needs: [UC-001]
requirement: [REQ-004]
realises: [FR-014, FR-015, FR-016, NFR-003, NFR-014]
status: approved
---

# UC-002: Watch regional traffic

## Goal

The dispatcher sees, live, every train and every track section in the regions they control, and is told when a train runs off its planned times.

**Trigger:** The dispatcher opens the regional display at the start of a shift, or after taking control of a region (UC-007).

## Preconditions

- The dispatcher is signed in and controls at least one region (RULE-004).

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-002-analysis-class.puml) · [robustness](diagrams/uc-002-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `openRegion(regionId)` | 1 | the dispatcher is signed in | the dispatcher's display subscribes to the region's trains and sections; the current picture is returned | AC-002-01, AC-002-02, AC-002-05 |
| `showTrain(trainId)` | 5 | the train is in the region | none: a query; returns the train's route, planned times and actual times | AC-002-04 |
| `acknowledgeAlert(alertId)` | 6 | the alert is open | the alert is marked acknowledged by the dispatcher; it stays listed until the train is within the margin | AC-002-04 |

## Design

The classes that do the work, each in the core, a port or an adapter of the tracking hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-002-design-sequence.puml) · [design class diagram](diagrams/uc-002-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive openRegion, showTrain and acknowledgeAlert | WatchRegionService | application | controller | it is the use case |
| know the region's controller | `network.Control` | port | mechanism: region control | decided once |
| know each train's latest position | `tracking.Positions` | port | indirection | tracking owns positions |
| work out lateness against the route | TrainRoute | domain | information expert | it holds the planned times at each section |
| decide whether lateness passes the margin | Region | domain | information expert | it holds the margin |
| redraw on each change | `console/dispatcher` | driving adapter | mechanism: live display | decided once |
| show a read-only view with the refusal | `console/dispatcher` | driving adapter | mechanism: refusals | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1 open | adapter | `tracking.Positions` | `console/dispatcher` |
| 2-3 show and redraw | adapter | the events in the ontology | `messaging` |
| 4 lateness | core | `planning.Routes` | `planning-client` |
| 5-6 route and acknowledge | core | `tracking.Positions` | `console/dispatcher` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing: the display only reads. |
| What else runs at the same time? | Tracking (UC-001) changes every position every second; protection (UC-008) raises warnings; other dispatchers route (UC-004, UC-005), close sections (UC-006) and hand over control (UC-007). The display must never show a half-applied change: it draws whole events, and a train's route and position are each drawn from one event. A handover (UC-007) can land while the dispatcher acknowledges an alert: the acknowledgement is refused if they no longer control the region. |
| How consistent is it? | Eventually consistent: each picture is at most 2 seconds behind the records (NFR-003). |
| What if a part crashes mid-way? | The console re-opens the region from the query ports and carries on; *a says what the dispatcher sees meanwhile. |
| What does the actor see while waiting? | The last picture, marked out of date after 2 seconds (*a). |
| What does it cost? | Every console subscribes to every position event of its regions. |
| Pattern and decision | Publish-subscribe to the ontology's events (live display mechanism). No ADR: the graphics product is a Choice still open. |

## Main success scenario

1. The dispatcher opens the regional display for a region they control.
2. The system shows every train in the region with its identity, position, speed, route and lateness, and every track section with its state: free, occupied, set for a route, or out of service; any order in force or conflict warning is shown beside its train.
3. As positions and section states change, the system redraws each train and section within 2 seconds of the change.
4. A train runs later than its route's planned time at a section by more than the region's margin: the system alerts the dispatcher, naming the train and how late it is.
5. The dispatcher selects the alerted train and sees its route and planned times beside its actual ones.
6. The dispatcher acknowledges the alert; the alert stays listed until the train is back within the margin.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-002-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. Open the display"] --> S2
  S2["2. Show trains and sections"] --> S3
  S3["3. Redraw within 2 s"] --> S4
  S4["4. Lateness alert"] --> S5
  S5["5. See the train's route"] --> S6
  S6["6. Acknowledge the alert"]
  S1 -- "1a. region not theirs" --> E1a["the system shows it read-only, with "You do not …"]
  S2 -- "2a. degraded position" --> E2a["the system shows it with its accuracy and a degr…"]
  S2 -- "2b. silent train" --> E2b["the system shows it at its last position, flashi…"]
  S4 -- "4a. running early" --> E4a["the system alerts the dispatcher in the same way"]
  S4 -- "4b. no route" --> E4b["the system shows it without lateness and raises …"]
```

## Extensions

- **1a.** The dispatcher asks for a region they do not control: the system shows it read-only, with "You do not control this region" above it.
- **2a.** A train's position is degraded: the system shows it with its accuracy and a degraded mark.
- **2b.** A train is Silent: the system shows it at its last position, flashing, with the time of its last report.
- **4a.** A train runs earlier than its planned time by more than the margin: the system alerts the dispatcher in the same way.
- **4b.** The train has no route (a light move or a train just accepted from a neighbour): the system shows it without lateness and raises no lateness alert.

### At any step

- **\*a.** The display loses its link to the services for more than 2 seconds: the system greys every train and section and shows "Display out of date since <time>" until the link returns; nothing on it is shown as current.
- **\*b.** Control of the region passes to another dispatcher (UC-007): the display turns read-only for the first and opens for the second.

## Postconditions

- On success: the dispatcher sees every train and section in the region, none older than 2 seconds; each lateness alert is listed until resolved.
- On any failure: the display says plainly that it is out of date; nothing changes in the records.

## Business rules

- RULE-004: the full display and its alerts go to the controlling dispatcher; others see it read-only.
- RULE-005: degraded positions are shown as degraded.

This use case changes no lifecycle state, so it has no state diagram.

## Acceptance criteria

In [UC-002.feature](UC-002.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| The brief's "every element of the rail system": track, not only trains | REQ-004 | adopted | AC-002-01 |
| A train 3 minutes late on a 2-minute margin alerts; 1 minute late does not | REQ-004 | adopted | AC-002-03 |

## Open questions

- OPEN-007: how many trains a display must carry
- OPEN-012: the 2-second freshness is assumed

## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Life check: does a use case let the dispatcher see conflicts and orders in force? | in: shown beside the train on the display | assumed: in: UC-002 step 2 |
| 2026-12-25 | Find by what you set: can the dispatcher filter the display by train, route or lateness? | no for now: the display shows every train; selecting one shows its route | assumed: no, select a train only (a missing filter is a choice) |
| 2026-12-25 | Can a dispatcher see a region they do not control? | yes, read-only | assumed: read-only |
| 2026-12-25 | Are early trains alerted too? | yes, with the same margin | assumed: yes |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-002 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-002? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
