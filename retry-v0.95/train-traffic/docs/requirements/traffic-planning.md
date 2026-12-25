# Traffic planning

Plan a region's traffic over a period, and draw up each train's route within that plan.

```mermaid
flowchart LR
  TP["Traffic planner"] -- "builds, checks, publishes" --> P["Traffic plan"]
  P -- "guides" --> R["Train route"]
  D["Dispatcher"] -- "draws up, changes, cancels" --> R
  R -- "issued to" --> OB["Onboard computer"]
  R -- "set by" --> WS["Interlocking"]
```

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-001 | The system shall let a traffic planner build a traffic plan for one region and one period, listing each planned service with its origin, destination, stops and timetabled times. | Should | Approved | REQ-001 |
| FR-002 | When a traffic planner asks for a traffic plan to be checked, the system shall report every pair of planned services that claim the same track section in overlapping times. | Should | Approved | REQ-001 |
| FR-003 | The system shall let a traffic planner publish a traffic plan whose check found no conflict, making it the plan dispatchers route from for its region and period. | Should | Approved | REQ-001 |
| FR-004 | The system shall let a traffic planner withdraw a published traffic plan, after which no new route is drawn from it. | Should | Approved | REQ-001 |
| FR-005 | The system shall let a traffic planner start a new traffic plan as a copy of an earlier one for the same region. | Could | Approved | REQ-001 |
| FR-006 | The system shall let the dispatcher controlling a region draw up a route for a train: the ordered track sections from its origin to its destination or the region's boundary, with a planned time at each, starting from its planned service in the published plan where there is one. | Must | Approved | REQ-002 |
| FR-007 | When a dispatcher submits a route, the system shall refuse it, naming the section, if any section is not connected to the next, is out of service, or is claimed by another train's route in an overlapping time. | Must | Approved | REQ-002 |
| FR-008 | When a route is accepted, the system shall issue it to the train's onboard computer and hold it as issued until the train engineer acknowledges it. | Must | Approved | REQ-002 |
| FR-009 | The system shall let the dispatcher controlling a region change the remaining route of a running train, checked as a new route and replacing the old one only once the train engineer acknowledges it. | Must | Approved | REQ-002 |
| FR-010 | The system shall let the dispatcher controlling a region cancel a train's route that the train has not yet started. | Should | Approved | REQ-002 |
| FR-011 | While a route is active, the system shall ask the interlocking to set the switches and signals of the sections ahead of the train, and show a section as set only once the interlocking confirms it. | Must | Approved | REQ-002 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-001 | Performance (route check) | 95% of route submissions are accepted or refused within 1 s, for a region at its peak load (load: OPEN-007) | load test at the region's peak | Must | Approved | REQ-002, REQ-010, CTX-007 |

## Requests

### REQ-001: Plan regional traffic

Asked by the customer, in the inception brief. From the [note](../notes/2026-12-25-train-traffic-brief.md).

> Plan the traffic for a region over a period of time, to guide how individual train routes are drawn up.

**Story:** As a traffic planner (assumed), I want to lay out a region's train traffic for a coming period, so that each train's route fits a plan that uses the network's capacity well.

**Why:** the brief's goals are lower operating costs and better use of resources.

### REQ-002: Route trains

Asked by the customer, in the inception brief: one of the two primary functions. From the [note](../notes/2026-12-25-train-traffic-brief.md).

> Route trains with computer assistance.

**Story:** As a dispatcher (assumed), I want the system to help me draw up and issue each train's route, so that trains run safely and on time without my working every path out by hand.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| A published plan needs a change: the planner withdraws it and publishes a corrected copy, rather than editing it in place | us | adopted | AC-003-12, AC-003-07 |
| Two services meet on a single-track section at the same minute: the check names both and the section | us | adopted | AC-003-03 |
| A train's route ends at the region's boundary, where a neighbouring operator or another region takes it on | us | adopted | AC-004-02 |
| A dispatcher submits the same route twice: the second has no further effect | us | adopted | AC-004-10 |
| The engineer does not acknowledge a route: the dispatcher is told and the train is not authorised onto it | us | adopted | AC-004-07 |

## Out of scope

- Removing a traffic plan: a plan is withdrawn and kept, never deleted.
- The interlocking's own vital logic (CTX-004).

## Open questions

- OPEN-003: what the system may command
- OPEN-007: how many trains, regions and dispatchers
- OPEN-011: how many planned services a plan, and how many sections a route, may hold

## Asked

No one could be asked during this run: each question was settled with its recommended answer.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Who draws up a regional plan? | a traffic planner, a role apart from dispatchers | assumed: a traffic planner → FR-001 |
| 2026-12-25 | Can a published plan be changed in place? | no: withdraw it and publish a corrected copy | assumed: no, withdraw and republish → FR-004, example |
| 2026-12-25 | Can a planner copy an earlier plan? | yes, as a Could | assumed: yes → FR-005 |
| 2026-12-25 | Can a plan be deleted? | no, withdrawn plans are kept | assumed: no → left out, plans are kept for the record |
| 2026-12-25 | Who may route a train? | only the dispatcher controlling its region | assumed: the controlling dispatcher → FR-006, FR-023 |
| 2026-12-25 | Can a route be changed or cancelled? | change a running train's remaining route; cancel one not started | assumed: both → FR-009, FR-010 |
| 2026-12-25 | Does the system set switches and signals itself? | it asks the existing interlocking, which stays the safety authority | assumed: it asks the interlocking → FR-011, OPEN-003 |
| 2026-12-25 | How big may a plan or route be? | unknown until the network is known | assumed: unknown → OPEN-011 |
| 2026-12-25 | How quickly must a route check answer? | within the brief's 1 s for operator input | assumed: 1 s → NFR-001 |

