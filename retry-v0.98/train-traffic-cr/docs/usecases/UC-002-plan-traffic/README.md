---
id: UC-002
uid: 01a2affb-8522-716b-9209-d25e2f769039
type: usecase
title: Plan traffic
level: user-goal
actor: Traffic planner
secondary_actors: []
contexts: [routing, railway]
concepts: [TrafficPlan, PlannedPath, Region, TrackSection, Train]
extends:
needs: []
requirement: [REQ-003]
realises: [FR-001, FR-002, NFR-009]
status: approved
---

# UC-002: Plan traffic

## Goal

The region has an active traffic plan for the period: each planned train's path and times, with no two trains on one section at once, so that routes are drawn up within it (UC-003).

**Trigger:** The traffic planner starts planning a region's traffic for a coming period.

## Preconditions

- The traffic planner is signed in, with their region.
- The region's track sections and the trains to plan are known to the railway context.

## Analysis

A traffic plan holds planned paths; submitting it checks them against each other. Diagrams: [analysis class diagram](diagrams/uc-002-analysis-class.puml) · [robustness](diagrams/uc-002-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `listPlans(region, period)` | 1 | the person plans or dispatches the region | nothing changes; the region's plans overlapping the period are listed with their status | AC-002-09 |
| `startPlan(region, period)` | 1 | the planner holds the region | a TrafficPlan is made, `draft`, for the region and period | AC-002-01, AC-002-03 |
| `addPath(plan, train, steps)` | 3 | the plan is `draft` | a PlannedPath is made in the plan for the train, with its sections and times | AC-002-01, AC-002-04 |
| `submitPlan(plan)` | 4 | the plan is `draft` | if no two paths overlap on a section (RULE-001) and no other active plan covers the period, the plan is `active`; otherwise it stays `draft` and the conflict is named | AC-002-01, AC-002-02, AC-002-05, AC-002-07, AC-002-08 |
| `endPlans(now)` | *c | the timer fires | each active plan whose period has passed is `ended` | AC-002-06 |

## Design

Placed in the routing hexagon, behind the console's planning screen. Diagrams: [design sequence](diagrams/uc-002-design-sequence.puml) · [design class diagram](diagrams/uc-002-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the planner's operations | PlanTrafficService | application | controller | it is the use case |
| check the planner may plan this region | PlanTrafficService | application | mechanism: who may do what | decided once |
| make the plan | TrafficPlan | domain | creator | the plan is the root |
| make each planned path | TrafficPlan | domain | creator | it contains its paths |
| find conflicting paths (RULE-001) | TrafficPlan | domain | information expert | it holds all its paths |
| know the region's sections and trains | `routing.Network` | port | protected variations | railway owns them |
| save the plan | `routing.Plans` | port | mechanism: keeping | decided once |
| report a refusal in business words | PlanTrafficService | application | mechanism: refusals | decided once |
| end plans whose period has passed | TrafficPlan | domain | information expert | it holds its period |

### Placed in the hexagon

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1 to 4 the planning screen | driving adapter | `routing.PlanTraffic` | `api/routing`, behind the `console` |
| 2, 3, 5, 6 the plan | core | — | — |
| 3a, 5 sections and trains | core | `routing.Network` | `railway/client` |
| 6 save | core | `routing.Plans` | `store/postgres` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | the plan row, for one save; a version number refuses a second submit made from an older copy |
| What else runs at the same time? | UC-003 draws routes from the region's active plan: it sees the old plan or the new one, never a half-saved one, since a plan becomes active in one save; the period timer (*c) |
| How consistent is it? | one transaction inside routing |
| What if a part crashes mid-way? | the draft is kept; a submit that did not commit leaves it draft |
| What does the actor see while waiting? | the plan stays a draft until the answer comes, within 1 s (NFR-009) |
| What does it cost? | one conflict check per submit, over the plan's paths |
| Pattern and decision | none |

## Main success scenario

1. The traffic planner starts a traffic plan for their region and a planning period.
2. The system makes a draft plan for the region and period.
3. The planner adds each train's planned path: the track sections it is to use, in order, and when it is to enter and leave each.
4. The planner submits the plan.
5. The system checks that no two planned paths put trains on the same track section at the same time (RULE-001).
6. The system makes the plan active for its period and confirms it to the planner.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-002-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [TrafficPlan lifecycle](../../ontology/routing/diagrams/traffic-plan-states.puml) · [this use case's state view](diagrams/uc-002-state.puml)

```mermaid
flowchart TD
  S1["1. start a plan"] --> S2
  S2["2. draft made"] --> S3
  S3["3. add paths"] --> S4
  S4["4. submit"] --> S5
  S5["5. check conflicts"] --> S6
  S6["6. plan active"]
  S1 -- "1a. another region" --> E1a["refused"]
  S3 -- "3a. unknown section or train" --> E3a["path refused"]
  S5 -- "5a. conflict" --> E5a["refused, stays draft"]
  S6 -- "6a. another active plan" --> E6a["refused, stays draft"]
```

## Extensions

- **1a.** The region is not the planner's own: the system refuses with "You cannot do this for that region." and makes no plan.
- **3a.** A path names a track section outside the region, or a train the railway does not know: the system refuses that path and names the section or train; the plan keeps its other paths.
- **5a.** Two paths put trains on the same section at overlapping times: the system refuses the plan with "Trains <a> and <b> would both be on section <s>."; the plan stays draft (FR-002).
- **6a.** Another plan for the region is already active for an overlapping period: the system refuses with "A plan for this region is already active for part of this period."; the plan stays draft.

### At any step

- **\*a.** The planner's session ends: the draft is kept, and they return to it after signing in.
- **\*b.** The planner submits twice: the second submit has no further effect.
- **\*c.** The plan's period passes while it is active: the system ends it.

## Postconditions

- On success: the region has one active plan for the period; its paths share no section at the same time.
- On any failure: the plan stays a draft, with the paths it had.

## Business rules

- RULE-001: no overlapping reservations
- RULE-002: a route follows its plan (used by UC-003)

## Acceptance criteria

In [UC-002.feature](UC-002.feature).

## Examples judged

| Example (from its request) | Verdict | Became |
|---|---|---|
| A train runs with no traffic plan for its region | adopted in UC-003: a route is drawn without a plan | AC-003-07 |

## Open questions

- OPEN-010: the planning period and what a plan holds
- OPEN-008: who plans

## Asked

As VBench's asked reference says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | May two plans be active for one region in overlapping periods? | no | assumed: no → 6a |
| 2026-12-26 | Can a planner change or withdraw an active plan? | out for now: no requirement asks it | assumed: out for now; TrafficPlan life_out not set, life.py may hint |
| 2026-12-26 | Can plans be listed or found by region and period? | yes, by region and period | assumed: yes, the planning screen lists a region's plans |
| 2026-12-26 | Gate 1: run /vbench:review-usecase UC-002 first? | yes | assumed: no (nobody to approve a review run; offered, not run) |
| 2026-12-26 | Approve UC-002? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve UC-002? | yes | yes (the user, 2026-12-26: "approve all when it's done") |
