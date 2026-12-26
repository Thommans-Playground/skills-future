---
uid: 01a2aff2-8e28-76f0-9708-a6f4beff27a7
type: architecture
service: health-service
contract: services/health-service/openapi.yaml (not written yet)
updated: 2026-12-26
status: approved
---

# health-service: endpoints and errors

The OpenAPI file will be the contract and win on any difference; it does not exist yet. Data: [data](../data/train-health.md). The Use case step column cites requirements until the use cases are written.

## Operations

| Operation | Method and path | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `onboardState` | `GET /trains/{id}/onboard` | UC-006 step 4 (FR-018) | dispatcher own region, maintenance engineer | 200, the latest reading of each system | yes |
| `recordMaintenance` | `POST /trains/{id}/maintenance` | UC-008 step 2 (FR-021) | maintenance engineer | 201, the record | no: send an `Idempotency-Key` |
| `listMaintenance` | `GET /trains/{id}/maintenance?system=` | UC-008 step 4 (FR-022) | dispatcher own region, maintenance engineer | 200, newest first | yes |

## Errors

Every error is a Problem Details body with a stable `code`; the console picks its message by `code`. "Not in your region" answers 404.

| Code | Status | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|---|
| `train.not-found` | 404 | no such train | "We could not find that train." | info | AC-008-04 |
| `request.invalid` | 400 | a field fails validation; `errors[]` names each field | the message beside each field | info | AC-008-03 |
| `auth.required` | 401 | at any step: not signed in, or the session ended | sent to sign in | info |  |
| `auth.forbidden` | 403 | the role or region may not do this | "You cannot do this for that region." | warn, with who and what | AC-006-06, AC-008-05 |
| `internal` | 500 | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `reading.out-of-range` | `health` | when a reading is outside its normal range | 1 | traffic-monitoring |
| `failure.likely` | `health` | when a prediction rises above its threshold | 1 | traffic-monitoring |
