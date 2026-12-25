---
id: UC-003
uid: 01a2ac4d-36d0-735c-aac7-e20781c190cd
type: usecase
title: Plan regional traffic
level: user-goal
actor: Traffic planner
secondary_actors: []
contexts: [planning, network]
concepts: [TrafficPlan, PlannedService, TrackSection, Region, TrafficPlanPublished]
extends: 
needs: []
requirement: [REQ-001]
realises: [FR-001, FR-002, FR-003, FR-004, FR-005]
status: approved
---

# UC-003: Plan regional traffic

## Goal

A traffic plan for one region and period is published, conflict-free, so that dispatchers draw routes from it.

**Trigger:** A coming period needs a plan for a region.

## Preconditions

- The traffic planner is signed in.
- The region's track sections are loaded.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-003-analysis-class.puml) · [robustness](diagrams/uc-003-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `createPlan(regionId, period, copyOf?)` | 1 | the planner is signed in | a Draft plan exists for the region and period; with copyOf, its services are copied | AC-003-01, AC-003-07 |
| `addService(planId, origin, destination, stops)` | 2 | the plan is Draft or Checked | a planned service is in the plan with its claimed sections and times; a Checked plan returns to Draft | AC-003-01, AC-003-06 |
| `findPlans(regionId, period)` | 1 | the planner is signed in | none: a query; the plans of the region overlapping the period, with their states | AC-003-11 |
| `checkPlan(planId)` | 3 | the plan is Draft | the plan is Checked, or stays Draft with the conflicts listed | AC-003-02, AC-003-03 |
| `publishPlan(planId)` | 5 | the plan is Checked | the plan is Published; TrafficPlanPublished sent | AC-003-04, AC-003-05 |
| `withdrawPlan(planId)` | 6a | the plan is Published | the plan is Withdrawn | AC-003-08 |

## Design

The classes that do the work, each in the core, a port or an adapter of the planning hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-003-design-sequence.puml) · [design class diagram](diagrams/uc-003-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the plan operations | PlanTrafficService | application | controller | it is the use case |
| make a plan, and copy one | TrafficPlan | domain | creator | a plan contains its services |
| work out the sections a service claims | PlannedService | domain | information expert | it holds its stops and times |
| find conflicting services | TrafficPlan | domain | information expert | it holds all its services (RULE-001) |
| refuse publish, change and republish by state | TrafficPlan | domain | information expert | it holds its state |
| know section states and connections | `network.Sections` | port | indirection | network owns them |
| keep the plan | `planning.PlanStore` | port | mechanism: keeping | decided once |
| refuse a stale save | TrafficPlan | domain | mechanism: two edits at once | decided once |
| report a refusal | PlanTrafficService | application | mechanism: refusals | decided once |
| publish TrafficPlanPublished | `planning.Events` | port | mechanism: messaging | decided once |
| log the publish and withdraw | `operations.Log` | port | mechanism: the log | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1-2 create, add | core | `planning.PlanTraffic`, `planning.PlanStore`, `network.Sections` | `console/planner`, `store`, `network-client` |
| 3-4 check | core | `planning.PlanTraffic` | `console/planner` |
| 5-6 publish | core | `planning.Events` | `messaging` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing is held: a version number on the plan refuses a stale save (*a). |
| What else runs at the same time? | Another planner may edit the same plan (*a). A dispatcher may close a section (UC-006) while the plan is checked: the check reads section states at that moment, and a section closed later shows as a warning when a route is drawn (UC-004). Dispatchers route from the previous published plan (UC-004) until this one is published: publishing swaps the plan in one step, never half. |
| How consistent is it? | One transaction per plan. |
| What if a part crashes mid-way? | An unsaved change is lost; the stored plan is whole. |
| What does the actor see while waiting? | The check's result, within the 1-second response (NFR-014) for a plan of the expected size (OPEN-011). |
| What does it cost? | The check compares every pair of services that share a section. |
| Pattern and decision | none |

## Main success scenario

1. The traffic planner looks up the region's plans for the period, then creates a plan for the region and period, empty or as a copy of an earlier plan for the same region.
2. The traffic planner adds each planned service: origin, destination, stops with their times; the system works out the sections each service claims and when.
3. The traffic planner asks for the plan to be checked.
4. The system finds no two services that claim the same section at overlapping times, and marks the plan Checked.
5. The traffic planner publishes the plan.
6. The system makes it the plan dispatchers route from for its region and period, and publishes TrafficPlanPublished.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-003-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [TrafficPlan lifecycle](../../ontology/planning/diagrams/traffic-plan-states.puml) · [this use case's view of TrafficPlan](diagrams/uc-003-state.puml)

```mermaid
flowchart TD
  S1["1. Create or copy a plan"] --> S2
  S2["2. Add planned services"] --> S3
  S3["3. Ask for a check"] --> S4
  S4["4. No conflicts: Checked"] --> S5
  S5["5. Publish"] --> S6
  S6["6. Dispatchers route from it"]
  S2 -- "2a. section closed" --> E2a["the system warns the planner, naming the section"]
  S4 -- "4a. conflicts found" --> E4a["the system lists each pair with the section and …"]
  S5 -- "5a. not checked" --> E5a["the system refuses: "Check the plan before publi…"]
  S2 -- "2b. published plan" --> E2b["the system refuses any change: "A published plan…"]
  S5 -- "5b. overlapping plan" --> E5b["the system refuses: "A plan for North is already…"]
  S6 -- "6a. withdraw later" --> E6a["the system marks it Withdrawn"]
```

## Extensions

- **2a.** A stop or a section on the service's way is out of service in the period: the system warns the planner, naming the section; the service can still be added.
- **4a.** Two services claim the same section at overlapping times: the system lists each pair with the section and times; the plan stays Draft.
- **5a.** The plan is still Draft: the system refuses: "Check the plan before publishing it".
- **2b.** The plan is Published: the system refuses any change: "A published plan cannot be changed; withdraw it and publish a corrected copy".
- **5b.** Another published plan for the same region overlaps the period: the system refuses: "A plan for North is already published for part of this period; withdraw it first".
- **6a.** Later, the planner withdraws the published plan: the system marks it Withdrawn; routes already issued from it stay; no new route is drawn from it.

### At any step

- **\*a.** Another planner saved the same plan meanwhile: the save is refused with "This plan was changed by someone else; reload it"; nothing is lost from the stored plan.
- **\*b.** The planner changes a Checked plan: it returns to Draft and must be checked again.

## Postconditions

- On success: a published, conflict-free plan for the region and period exists; dispatchers see it.
- On any failure: the plan stays as it was saved; a refused publish changes nothing.

## Business rules

- RULE-001: planned services never overlap on a section.

## Acceptance criteria

In [UC-003.feature](UC-003.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| A published plan needs a change: withdraw and publish a corrected copy | REQ-001 | adopted | AC-003-07 |
| Two services meet on a single-track section at the same minute | REQ-001 | adopted | AC-003-03 |

## Open questions

- OPEN-011: how many services a plan may hold, and what the planner sees at the limit

## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Life check: does a use case see traffic plans? | in: find a region's plans for a period | assumed: in: findPlans, UC-003 step 1 |
| 2026-12-25 | Find by what you set: can a planner list plans by region and period? | yes, the plan list is by region and period | assumed: yes, opening a plan is by region and period |
| 2026-12-25 | Can a service cross a closed section? | yes, with a warning | assumed: yes, with a warning |
| 2026-12-25 | Can a withdrawn plan be published again? | no: copy it | assumed: no, copy it |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-003 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-003? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
