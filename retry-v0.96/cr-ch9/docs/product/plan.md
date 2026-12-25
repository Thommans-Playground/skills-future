---
uid: 01a2ac37-17ad-704d-819f-9f3e419e4822
type: product
updated: 2026-12-25
status: approved
---

# Plan

A draft from the requests (REQ-001 to REQ-010), before requirements exist. No one confirmed the priorities: they are
proposals.

## Story map

| | Plan | Route | Track and watch | Protect | Look after trains | Cross the boundary | Run the system |
|---|---|---|---|---|---|---|---|
| First slice | a plan for one region and one period, checked for conflicts (REQ-001) | draw up and issue one train's route from the plan (REQ-002) | fuse GPS and one own source into a live position for each train, on the dispatcher's display (REQ-003, REQ-004) | warn of a predicted conflict and stop a train automatically; dispatcher orders a stop (REQ-006) | read onboard sensors and alarm out-of-range values (REQ-007) | | see each node's health and fail over to its standby (new) |
| Next | publish and withdraw plans (REQ-001) | change a running train's route (REQ-002) | take a track section out of service and back (new); hand a region's control to another dispatcher (new) | slow and hold orders, release after a stop (REQ-006) | record maintenance (REQ-009); predict failure against the journey (REQ-008) | offer and accept trains at the boundary (REQ-005) | |
| Later | | | | | | | |

## What breaks without each part

| Part | Without it, the user | First slice, later or drop |
|---|---|---|
| Live position (REQ-003) | cannot start: routing, protection and the display all need it | first slice |
| Route a train (REQ-002) | cannot start: a train has nothing to follow | first slice |
| Protection (REQ-006) | a collision risk goes unseen: unsafe to run | first slice |
| Onboard monitoring (REQ-007) | a fault surfaces only when it bites | first slice, thin |
| Regional plan (REQ-001) | routes are drawn without a plan: works, less efficiently | first slice, thin (one period, one region) |
| Failure prediction (REQ-008) | loses early warning only | later |
| Maintenance record (REQ-009) | prediction loses its starting point; history on paper | later |
| Boundary handover (REQ-005) | trains crossing the border are handled by phone | later |
| Fail over (new) | one node failure stops a function: 99.99% not met | first slice |

## What comes before what

The first slices, in order: the live position comes first, since routing, protection and the display read it; then
routing from a plan; then protection; then onboard monitoring. The use case pages will hold the order once written.

## Priorities

| Item | ID | Must, Should, Could, Won't | Why |
|---|---|---|---|
| Track every train | REQ-003 | Must | every function rests on it |
| Monitor regional traffic | REQ-004 | Must | the dispatcher's view |
| Route trains | REQ-002 | Must | a primary function |
| Help avoid collisions | REQ-006 | Must | safety |
| Monitor onboard systems | REQ-007 | Must | a primary function |
| Qualities | REQ-010 | Must | the brief's hard limits |
| Keep the system running through a failure | new | Must | 99.99% with full redundancy (REQ-010) |
| Plan regional traffic | REQ-001 | Should | guides routing; routes can be drawn without it at first |
| Predict onboard failures | REQ-008 | Should | needs monitoring and maintenance records first |
| Record maintenance | REQ-009 | Should | feeds prediction |
| Interoperate with neighbours | REQ-005 | Should | needs a working region first, and OPEN-008 settled |
| Take a track section out of service | new | Should | routes and protection must know closed track |
| Hand a region's control to another dispatcher | new | Should | shifts change; one controller at a time |

## Riskiest assumptions

| Assumption | Cheapest test, and its kind | What would change the plan |
|---|---|---|
| GPS plus the railway's own resources give position to 10 yards and speed to 1.5 mph, at 250 mph and in tunnels (REQ-003, REQ-010) | proof of concept: one train on a test track | more own resources (transponders) in the first slice, or a new target |
| The system may stop trains itself (REQ-006, OPEN-003) | ask the customer and the regulator | protection becomes advice to the dispatcher and the existing onboard protection |
| Off-the-shelf nodes can run as hot standby pairs at 99.99% (OPEN-004) | proof of concept: fail one node of a pair under load | another redundancy scheme, or a decision record on special hardware |
| Predictions are accurate enough to act on (REQ-008) | proof of value: predictions against a period of real records | prediction stays advice and moves later |

## Hypotheses

> We believe fusing GPS with the railway's own position sources for dispatchers will lead to positions they can act
> on. We will know we are right when 95% of positions are within 10 yards of a surveyed reference on a test run by the
> end of the first slice. We will check it by a proof of concept on a test track.

| # | Hypothesis | Risk if wrong, and why that level | Threshold | Test | Compared with |
|---|---|---|---|---|---|
| 1 | fused position meets 10 yards and 1.5 mph | high: routing, protection and display rest on it | 95% of fixes within 10 yards (the 95% is a suggestion, OPEN-006) | proof of concept | baseline only |
| 2 | one node of a pair can fail with no loss of positions or orders | high: 99.99% rests on it | no lost update in a failover test | proof of concept | baseline only |
| 3 | failure predictions are worth acting on | medium: only prediction and its rerouting fall | unknown: set with the customer | proof of value | failures in the same period without prediction |

## Releases and gates

| Release | What it proves | In it | Exit criteria | If missed |
|---|---|---|---|---|
| 1 | one region can be tracked, routed and protected safely | the first slice row | hypotheses 1 and 2 met | stop and revisit position sources or redundancy |
| 2 | the whole region's day runs on the system | the next row | release 1 exit met; dispatchers' trial in one region | another round in one region |

Dates: unknown.

**What each release needs inside:**

| Promise to users | Engineering | Compliance and data | Support and sales | People |
|---|---|---|---|---|
| Release 1: an accurate, protected region | position fusion, redundancy pairs, the messaging between nodes | safety case to the standards (OPEN-001) | control centre training | the architecture group; device subcontractors |
| Release 2: the region's whole day | planning, maintenance records, boundary exchange | agreement with neighbours (OPEN-008) | | |

## Suggested changes

For `/vbench:requirements` to take in as requests:

- **new:** keep the system running through a failure: who sees each node's health and fails over (from REQ-010's redundancy, and who runs the system).
- **new:** take a track section out of service and back, so routes and protection know closed track.
- **new:** hand a region's control from one dispatcher to another at a shift change.
