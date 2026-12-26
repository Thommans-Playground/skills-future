---
uid: 01a2afe7-e815-76bb-b51c-42ce582427f7
type: product
updated: 2026-12-26
status: approved
---

# Plan

Planned from the requests (REQ-001 to REQ-016), before requirements exist. A draft: nobody has agreed the slice or the
priorities.

## Story map

Across the top, the work in the order it happens on the railway.

| | Plan the traffic | Route trains | Track trains | Watch traffic and trains | Protect | Maintain |
|---|---|---|---|---|---|---|
| First slice | Hold one region's plan for a period (REQ-003) | Draw and issue a route for a train within the plan (REQ-001) | Know each train's position and speed from GPS and own sensors (REQ-005, REQ-014) | See all trains in the region (REQ-006); see a train's onboard state (REQ-002) | Warn of a threatened collision and stop the trains, with a person able to intervene (REQ-007) | Record a maintenance job on a train (REQ-008) |
| Next | | Re-route around a blockage or a failing train (REQ-001, REQ-004) | Locate a train where GPS cannot (REQ-005, OPEN-002) | Predict onboard failure against the journey ahead (REQ-004) | | Use maintenance history in prediction (REQ-004, REQ-008) |
| Later | | Exchange trains with neighbouring operators at the boundary (REQ-011) | | | | |

## What breaks without each part

| Part | Without it, the user | First slice, later or drop |
|---|---|---|
| Tracking (REQ-005) | cannot start: routing, monitoring and protection have no positions | first slice |
| Routing (REQ-001) | cannot start: no train has a route | first slice |
| Collision avoidance (REQ-007) | gets stuck: no train can run safely under the system | first slice |
| Traffic monitoring (REQ-006) | gets stuck: the dispatcher cannot see the region | first slice |
| Traffic plan (REQ-003) | routes are drawn without a plan; works for a few trains, worse later | first slice, thin |
| Onboard monitoring (REQ-002) | loses something later: faults found on the line | first slice, thin |
| Maintenance records (REQ-008) | loses something later: no history to judge health by | first slice, thin |
| Failure prediction (REQ-004) | notices nothing at first; plans break more often later | later |
| Boundary exchange (REQ-011) | notices nothing inside one region | later |

## What comes before what

Tracking comes first, since routing, monitoring and protection read positions (REQ-005); then the traffic plan and
routing; then monitoring and protection; then onboard monitoring, maintenance and, last, failure prediction, which
reads the journey, the onboard state and the maintenance history. Once the use case pages exist, the order is
`docs/usecases/diagrams/dependency-graph.puml`.

## Priorities

| Item | ID | Must, Should, Could, Won't | Why |
|---|---|---|---|
| Route trains | REQ-001 | Must | A primary function (the brief) |
| Monitor onboard systems | REQ-002 | Must | A primary function (the brief) |
| Plan regional traffic | REQ-003 | Should | Guides routing; routes can be drawn without it at first |
| Predict onboard failure | REQ-004 | Should | Needs onboard data and history first (OPEN-011) |
| Track every train | REQ-005 | Must | Everything reads positions |
| Monitor regional traffic | REQ-006 | Must | The dispatcher's view |
| Help avoid collisions | REQ-007 | Must | Safety (REQ-009) |
| Record maintenance | REQ-008 | Should | Feeds prediction; not on the live path |
| Safe transport | REQ-009 | Must | The brief's first quality |
| Speeds up to 250 mph | REQ-010 | Must | Stated quality |
| Interoperate with neighbours | REQ-011 | Should | Matters at the boundary only |
| Reuse existing equipment | REQ-012 | Should | "As far as possible" (the brief) |
| Availability and redundancy | REQ-013 | Must | Stated quality |
| Position and speed accuracy | REQ-014 | Must | Stated quality; collision avoidance rests on it |
| Respond within a second | REQ-015 | Must | Stated quality |
| Maintainable and evolvable | REQ-016 | Must | Requirements and hardware will change (the brief) |

## Riskiest assumptions

| Assumption | Cheapest test, and its kind | What would change the plan |
|---|---|---|
| A position to 10 yards can be had live at 250 mph within the response time | Proof of concept: GPS with the system's own sensors on a test train | If not, tracking needs trackside sensors throughout, and protection margins grow |
| Dispatchers and planners are the users | Ask the customer; observe a control room (OPEN-008) | Other users change the access matrix and the use cases' actors |
| Onboard equipment reports enough to predict failure | Inventory of onboard data (OPEN-011) | If not, prediction waits for new onboard equipment |

## Hypotheses

> We believe tracking every train with GPS and the system's own sensors for the operator will lead to positions good
> enough for routing and protection. We will know we are right when positions are within 10 yards and speeds within
> 1.5 mph by the end of the first slice. We will check it by a proof of concept on a test train.

| # | Hypothesis | Risk if wrong, and why that level | Threshold | Test | Compared with |
|---|---|---|---|---|---|
| 1 | Tracking gives positions good enough for routing and protection | high: routing, monitoring and protection all rest on it | within 10 yards and 1.5 mph (REQ-014), age unknown (OPEN-003) | proof of concept | survey positions and calibrated speed |
| 2 | Routes the system draws are accepted by dispatchers | medium: routing is a primary function | unknown | proof of value in one region | baseline only |

## Releases and gates

| Release | What it proves | In it | Exit criteria | If missed |
|---|---|---|---|---|
| 1 | One region can be tracked, routed, watched and protected | the first slice | hypothesis 1 met; every first-slice use case's criteria pass | stop and re-plan tracking before adding functions |
| 2 | Failures can be foreseen and worked around | the Next row | hypothesis 2 met; unknown | try again with what changes |
| 3 | Trains cross the boundary | the Later row | unknown | unknown |

Dates are unknown: each release starts when the gate before it is met.

**What each release needs inside:**

| Promise to users | Engineering | Compliance and data | Support and sales | People |
|---|---|---|---|---|
| Release 1: one region tracked, routed and protected | redundant, distributed runtime (REQ-013) | the standards named (OPEN-001) | control-room training (unknown) | central architecture group; subcontracted teams (the brief) |

## Suggested changes

None: every story cites a request.
