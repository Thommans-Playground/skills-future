---
uid: 01a2aff2-8e2a-7a0d-9f5f-957a0a7b0b71
type: architecture
service: routing-service
contract: services/routing-service/openapi.yaml (not written yet)
updated: 2026-12-26
status: approved
---

# routing-service: endpoints and errors

The OpenAPI file will be the contract and win on any difference; it does not exist yet. Data: [data](../data/routing.md). The Use case step column cites requirements until the use cases are written.

## Operations

| Operation | Method and path | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `startPlan` | `POST /regions/{id}/plans` | UC-002 step 1 (FR-001) | traffic planner, own region | 201, the draft plan | no: send an `Idempotency-Key` |
| `addPath` | `POST /plans/{id}/paths` | UC-002 step 3 (FR-001) | traffic planner, own region | 201, the planned path | no: send an `Idempotency-Key` |
| `submitPlan` | `POST /plans/{id}/submit` | UC-002 step 4 (FR-001, FR-002) | traffic planner, own region | 201, the active plan | no: send an `Idempotency-Key` |
| `listPlans` | `GET /regions/{id}/plans?from=&to=` | UC-002 step 1 (FR-001) | traffic planner, dispatcher, own region | 200, the region's plans for the period | yes |
| `drawRoute` | `POST /trains/{id}/routes` | UC-003 step 1 (FR-003) | dispatcher, own region | 201, the proposed route | no: send an `Idempotency-Key` |
| `approveRoute` | `POST /routes/{id}/approve` | UC-003 step 4 (FR-005) | dispatcher, own region | 200, the issued route | yes |
| `rejectRoute` | `POST /routes/{id}/reject` | UC-003 4a (FR-005) | dispatcher, own region | 200 | yes |

## Errors

Every error is a Problem Details body with a stable `code`; the console picks its message by `code`. "Not in your region" answers 404.

| Code | Status | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|---|
| `plan.conflict` | 409 | two planned trains on one section at once, or another plan is active for part of the period | "Trains <a> and <b> would both be on section <s>." | info | AC-002-02, AC-002-05 |
| `route.no-path` | 409 | no free, available path to the destination | "No free route to the destination now." | info | AC-003-08, AC-003-03 |
| `route.bad-state` | 409 | the route's lifecycle refuses the move | "This route is already <state>." | info | AC-003-06 |
| `route.not-found` | 404 | no such route, or not in the dispatcher's region | "We could not find that route." | info |  |
| `auth.required` | 401 | at any step: not signed in, or the session ended | sent to sign in | info |  |
| `auth.forbidden` | 403 | the role or region may not do this | "You cannot do this for that region." | warn, with who and what | AC-002-03, AC-003-11 |
| `internal` | 500 | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `route.issued` | `routes` | when a dispatcher approves a route, after the save commits | 1 | train-tracking, collision-avoidance, traffic-monitoring, train-health |
