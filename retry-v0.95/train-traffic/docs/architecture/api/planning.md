---
uid: 01a2ac40-fd30-7b30-8e63-1f41c5492d44
type: architecture
service: planning
contract: not written yet: the operations below are the driving ports' calls; the message format waits for the messaging decision
updated: 2026-12-25
status: approved
---

# Planning: operations and errors

The calls this service answers, through its driving ports on the [hexagons page](../hexagons.md), and what each
failure means. The use case step each operation serves is filled by `/vbench:usecase`. Data: [data](../data/planning.md).

## Operations

| Operation | Port | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `findPlans` | `planning.PlanTraffic` | UC-003 step 1 | traffic planner | the changed record | yes, with a request ID |
| `createPlan` | `planning.PlanTraffic` | UC-003 step 1 | traffic planner | the changed record | yes, with a request ID |
| `addService` | `planning.PlanTraffic` | UC-003 step 2 | traffic planner | the changed record | yes, with a request ID |
| `checkPlan` | `planning.PlanTraffic` | UC-003 step 3 | traffic planner | the changed record | yes |
| `publishPlan` | `planning.PlanTraffic` | UC-003 step 5 | traffic planner | the changed record | yes, with a request ID |
| `withdrawPlan` | `planning.PlanTraffic` | UC-003 6a | traffic planner | the changed record | yes, with a request ID |
| `drawUpRoute` | `planning.RouteTrain` | UC-004 step 1 | dispatcher, own regions | the changed record | yes, with a request ID |
| `submitRoute` | `planning.RouteTrain` | UC-004 step 3 | dispatcher, own regions | the changed record | yes, with a request ID |
| `acknowledgeRoute` | `planning.RouteTrain` | UC-004 step 6, UC-005 step 5 | train engineer, own train | the changed record | yes |
| `sectionSet` | `planning.RouteTrain` | UC-004 step 8 | interlocking adapter | the changed record | yes, with a request ID |
| `changeRoute` | `planning.RouteTrain` | UC-005 step 3 | dispatcher, own regions | the changed record | yes, with a request ID |
| `cancelRoute` | `planning.RouteTrain` | UC-005 1a | dispatcher, own regions | the changed record | yes, with a request ID |
| `activeRoute` | `planning.Routes` | UC-002 step 4, UC-011 step 4 | services | the changed record | yes |

## Errors

Every error has a stable `code`; the console picks its message by code.

| Code | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|
| `auth.forbidden` | the role may not do this, or the dispatcher does not control the region | "You do not control this region." | warn, with who and what | AC-004-11 |
| `traffic-plan.bad-state` | `Draft`: publish | "Check the plan before publishing it"; it stays Draft | info | AC-003-05 |
| `traffic-plan.bad-state` | `Published`: change | "A published plan cannot be changed; withdraw it and publish a corrected copy" | info | AC-003-12 |
| `traffic-plan.bad-state` | `Withdrawn`: publish | "A withdrawn plan cannot be published again; copy it" | info | AC-003-05 |
| `train-route.bad-state` | `Proposed`: submit with a closed or claimed section | "Section <id> is not available"; it stays Proposed | info | AC-004-04 |
| `train-route.bad-state` | `Active`: cancel | "The train is running; change its route instead" | info | AC-005-05 |
| `train-route.bad-state` | `Completed`: change | "This route is finished" | info | AC-005-07 |
| `internal` | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `TrafficPlanPublished` | `planning` | after the save commits | 1 | see the [ontology's Events table](../../ontology/README.md#events) |
| `RouteIssued` | `planning` | after the save commits | 1 | see the [ontology's Events table](../../ontology/README.md#events) |
