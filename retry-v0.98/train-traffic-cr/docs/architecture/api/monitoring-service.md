---
uid: 01a2aff2-8e29-775c-9365-45f6366c08d4
type: architecture
service: monitoring-service
contract: services/monitoring-service/openapi.yaml (not written yet)
updated: 2026-12-26
status: approved
---

# monitoring-service: endpoints and errors

The OpenAPI file will be the contract and win on any difference; it does not exist yet. Data: [data](../data/traffic-monitoring.md). The Use case step column cites requirements until the use cases are written.

## Operations

| Operation | Method and path | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `regionPicture` | `GET /regions/{id}/picture` | UC-004 step 1 (FR-010) | dispatcher, planner, own region | 200, every train with position, speed and route | yes |
| `listAlerts` | `GET /regions/{id}/alerts` | UC-004 5a, 3a, *a (FR-009, FR-011) | dispatcher, own region | 200, the raised alerts | yes |
| `alertStream` | `WebSocket /regions/{id}/alerts` | UC-004 5a (FR-011) | dispatcher, own region | alerts as they are raised and cleared | yes |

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
| none: it consumes events only | | | | |
