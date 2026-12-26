---
uid: 01a2aff2-8e2a-7077-9ae9-9017ee9db75f
type: architecture
service: railway-service
contract: services/railway-service/openapi.yaml (not written yet)
updated: 2026-12-26
status: approved
---

# railway-service: endpoints and errors

The OpenAPI file will be the contract and win on any difference; it does not exist yet. Data: [data](../data/railway.md). The Use case step column cites requirements until the use cases are written.

## Operations

| Operation | Method and path | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `getNetwork` | `GET /regions/{id}` | read by UC-002, UC-003, UC-005 (FR-010) | all roles, own region | 200, the region's sections and trains | yes |
| `closeSection` | `POST /sections/{id}/close` | no use case yet (FR-006, OPEN-016) | trackside feed, dispatcher own region | 200 | yes |
| `reopenSection` | `POST /sections/{id}/reopen` | no use case yet (FR-006, OPEN-016) | dispatcher own region | 200 | yes |

## Errors

Every error is a Problem Details body with a stable `code`; the console picks its message by `code`. "Not in your region" answers 404.

| Code | Status | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|---|
| `section.not-found` | 404 | no such section | "We could not find that track section." | info |  |
| `auth.required` | 401 | at any step: not signed in, or the session ended | sent to sign in | info |  |
| `auth.forbidden` | 403 | the role or region may not do this | "You cannot do this for that region." | warn, with who and what |  |
| `internal` | 500 | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `track-section.closed` | `network` | when a section is closed, after the save commits | 1 | routing |
