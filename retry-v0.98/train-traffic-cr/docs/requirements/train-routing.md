# Train routing

Plan a region's traffic over a period, and draw up and give each train its route.

```mermaid
flowchart LR
  P["Traffic planner"] -- "plans a region's traffic" --> TP["Traffic plan"]
  D["Dispatcher"] -- "approves a route" --> R["Route"]
  TP -- "bounds" --> R
  R -- "sent to" --> T["Train and trackside equipment"]
```

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-001 | The system shall hold, for each region, a traffic plan for a planning period that lists each train planned to run, with its planned path and times. | Should | Approved | REQ-003 |
| FR-002 | If a traffic plan submitted by a traffic planner would put two trains on the same track section at the same time, then the system shall refuse the plan and name the conflicting trains and section. | Should | Approved | REQ-003 |
| FR-003 | When a train is due to run, the system shall draw up its route: the track sections from its origin to its destination, with the time it is to enter each, within its region's traffic plan where one exists. | Must | Approved | REQ-001 |
| FR-004 | The system shall never propose or issue a route that reserves a track section for a train while that section is reserved for another train. | Must | Approved | REQ-001 |
| FR-005 | When a dispatcher approves a route, the system shall send it to the train and to the trackside equipment along it. | Must | Approved | REQ-001 |
| FR-006 | If a track section on a train's issued route becomes unavailable, then the system shall propose a new route for that train to the dispatcher. | Must | Approved | REQ-001 |

## Non-functional requirements

None of this capability's own: response time and availability are in [system.md](system.md).

## Requests

### REQ-001: Route trains

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 1.

> Route trains with the computer's help: computer-assisted train routing is one of the system's two primary functions.

**Story:** As a dispatcher **(assumed)**, I want the system to help me route each train, so that trains move safely and
predictably at lower operating cost.

**Why:** the operator must balance cost against safety, and more traffic against efficient, predictable scheduling.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| A train's route crosses a junction already reserved for another train at that time | us | | |
| A section on an issued route is closed by a failed switch | us | | |
| A train runs with no traffic plan for its region | us | | |

### REQ-003: Plan regional traffic

Asked by the customer (railway operator), 2026-12-26. From the [brief](../notes/2026-12-26-train-traffic-brief.md), item 3.

> Plan the traffic of a region over a period of time, to guide how individual train routes are drawn up.

**Story:** As a traffic planner **(assumed)**, I want to plan a region's traffic for a period ahead, so that each train's
route is drawn up within a plan that uses the network well.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Who routes and who plans? | a dispatcher routes, a traffic planner plans | assumed: a dispatcher routes, a traffic planner plans → OPEN-008 |
| 2026-12-26 | Does the system issue a route on its own, or does a person approve it first? | a dispatcher approves each route | assumed: a dispatcher approves each route → FR-005 |
| 2026-12-26 | What does a traffic plan hold? | each train's planned path and times for the period | assumed: each train's planned path and times → FR-001, OPEN-010 |
| 2026-12-26 | May a route be drawn when no traffic plan covers the train? | yes, routing works without a plan | assumed: yes → FR-003 |

## Open questions

- OPEN-010: the planning period, and what a traffic plan holds
- OPEN-008: who routes and who plans
