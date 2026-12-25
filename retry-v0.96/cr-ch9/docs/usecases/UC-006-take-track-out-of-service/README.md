---
id: UC-006
uid: 01a2ac4d-36d7-7c8e-8d4c-3e20708c6eee
type: usecase
title: Take a track section out of service
level: user-goal
actor: Dispatcher
secondary_actors: []
contexts: [network, planning]
concepts: [TrackSection, Region, TrainRoute, SectionClosed]
extends: 
needs: []
requirement: [REQ-012]
realises: [FR-017, FR-018, NFR-018]
status: approved
---

# UC-006: Take a track section out of service

## Goal

A track section is closed to new routes, with a reason, and the dispatcher knows which trains are routed over it; later it is returned to service.

**Trigger:** Works are due on a section, or an obstruction is reported.

## Preconditions

- The dispatcher controls the section's region (RULE-004).

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-006-analysis-class.puml) · [robustness](diagrams/uc-006-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `takeOutOfService(sectionId, reason)` | 1-3 | the dispatcher controls the region; the section is InService | the section is OutOfService with the reason; SectionClosed sent; the trains routed over it are returned; a log entry is written | AC-006-01, AC-006-02, AC-006-04 |
| `returnToService(sectionId)` | 5-6 | the section is OutOfService | the section is InService; a log entry is written | AC-006-05 |

## Design

The classes that do the work, each in the core, a port or an adapter of the network hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-006-design-sequence.puml) · [design class diagram](diagrams/uc-006-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive take out and return | ManageTrackService | application | controller | it is the use case |
| change the section's state and keep the reason | TrackSection | domain | information expert | it holds its state |
| check control | Region | domain | mechanism: region control | decided once |
| list routes crossing the section | `planning.Routes` | port | indirection | planning owns routes |
| keep the section | `network.SectionStore` | port | mechanism: keeping | decided once |
| publish SectionClosed | `network.Events` | port | mechanism: messaging | decided once |
| log who, when and why | `operations.Log` | port | mechanism: the log | decided once |
| refuse and say why | ManageTrackService | application | mechanism: refusals | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1-2 close | core | `network.ManageTrack`, `network.SectionStore`, `network.Events` | `console/dispatcher`, `store`, `messaging` |
| 3 list | core | `planning.Routes` | `planning-client` |
| 5-6 return | core | `network.ManageTrack` | `console/dispatcher` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing held; the section's version orders a closure against a route check that reads it (UC-004). |
| What else runs at the same time? | A route check in planning (UC-004, UC-005) may read the section as the closure lands: whichever commits first wins, and a route issued just before the closure is in the list of step 3. The traffic planner may be checking a plan (UC-003) that uses the section: the plan is warned, not refused. Trains keep running over it (UC-001): closing does not stop them (3a). |
| How consistent is it? | One transaction in network; planning learns of it through SectionClosed. |
| What if a part crashes mid-way? | The closure is kept or not; SectionClosed is sent after the save and repeated safely. |
| What does the actor see while waiting? | The section shown out of service and the list of trains. |
| What does it cost? | One query to planning for routes crossing the section. |
| Pattern and decision | none |

## Main success scenario

1. The dispatcher selects a section on the display and chooses to take it out of service, giving a reason.
2. The system marks the section OutOfService with the reason, and publishes SectionClosed.
3. The system lists for the dispatcher every train whose route crosses the section, with the time it is due there.
4. The dispatcher reroutes each listed train (UC-005).
5. When the works end, the dispatcher returns the section to service.
6. The system marks it InService; routes may cross it again.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-006-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [TrackSection lifecycle](../../ontology/network/diagrams/track-section-states.puml) · [this use case's view of TrackSection](diagrams/uc-006-state.puml)

```mermaid
flowchart TD
  S1["1. Select, give a reason"] --> S2
  S2["2. OutOfService; SectionClosed"] --> S3
  S3["3. List trains routed over it"] --> S4
  S4["4. Reroute them (UC-005)"] --> S5
  S5["5. Return to service"] --> S6
  S6["6. InService again"]
  S1 -- "1a. no reason" --> E1a["the system asks for one"]
  S2 -- "2a. already closed" --> E2a["the system refuses: "Section S14 is already out …"]
  S3 -- "3a. train on it now" --> E3a["the system lists it first, marked "on the sectio…"]
  S3 -- "3b. no trains listed" --> E3b["the system says so"]
```

## Extensions

- **1a.** No reason is given: the system asks for one; nothing changes until it is given.
- **2a.** The section is already out of service: the system refuses: "Section S14 is already out of service".
- **3a.** A train is on the section now: the system lists it first, marked "on the section now"; closing the section does not stop it, which is an order the dispatcher gives (UC-009).
- **3b.** No route crosses it: the system says so.

### At any step

- **\*a.** The dispatcher does not control the region: the system refuses: "You do not control this region".
- **\*b.** Each closing and return is written to the log with who, when and the reason (NFR-018).

## Postconditions

- On success: the section is OutOfService with its reason, no new route crosses it, and the dispatcher has the list of trains to reroute; or it is back InService.
- On any failure: the section's state is unchanged.

## Business rules

- RULE-004: only the controlling dispatcher closes track.
- RULE-012: a closed section takes no route.

## Acceptance criteria

In [UC-006.feature](UC-006.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| Works on a section: close it and list the trains routed over it | REQ-012 | adopted | AC-006-01 |

## Open questions


## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Must a reason be given? | yes | assumed: yes |
| 2026-12-25 | Does closing a section stop a train on it? | no: that is an order (UC-009) | assumed: no |
| 2026-12-25 | Find by what you set: can the dispatcher list closed sections and their reasons? | yes, on the display (UC-002) | assumed: yes, shown on the display |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-006 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-006? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
