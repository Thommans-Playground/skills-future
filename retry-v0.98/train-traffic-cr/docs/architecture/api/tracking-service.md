---
uid: 01a2aff2-8e2b-7606-a9c6-4baec8fedcf0
type: architecture
service: tracking-service
contract: services/tracking-service/openapi.yaml (not written yet)
updated: 2026-12-26
status: approved
---

# tracking-service: endpoints and errors

The OpenAPI file will be the contract and win on any difference; it does not exist yet. Data: [data](../data/train-tracking.md). The Use case step column cites requirements until the use cases are written.

## Operations

| Operation | Method and path | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `listTrains` | `GET /regions/{id}/trains` | read by UC-004 step 2 (FR-010) | dispatcher, planner, own region | 200, the tracked trains | yes |

## Errors

Every error is a Problem Details body with a stable `code`; the console picks its message by `code`. "Not in your region" answers 404.

| Code | Status | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|---|
| `auth.required` | 401 | at any step: not signed in, or the session ended | sent to sign in | info |  |
| `auth.forbidden` | 403 | the role or region may not do this | "You cannot do this for that region." | warn, with who and what | AC-004-06 |
| `internal` | 500 | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `position.determined` | `positions` | on each new fix, after the save commits | 1 | collision-avoidance, traffic-monitoring, routing |
| `position.lost` | `positions` | when a train's reporting interval passes with no fix | 1 | collision-avoidance, traffic-monitoring |
