---
uid: 01a2aff2-8e24-7c7a-81ee-365caa3c888d
type: architecture
service: collision-service
contract: services/collision-service/openapi.yaml (not written yet)
updated: 2026-12-26
status: approved
---

# collision-service: endpoints and errors

The OpenAPI file will be the contract and win on any difference; it does not exist yet. Data: [data](../data/collision-avoidance.md). The Use case step column cites requirements until the use cases are written.

## Operations

| Operation | Method and path | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `orderStop` | `POST /collisions/{id}/stop` | UC-005 *a (FR-015) | dispatcher, either train's region | 200, the stop order sent | yes, for the same train |

## Errors

Every error is a Problem Details body with a stable `code`; the console picks its message by `code`. "Not in your region" answers 404.

| Code | Status | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|---|
| `collision.not-found` | 404 | no such collision, or not in the dispatcher's regions | "We could not find that collision." | info | AC-005-08 |
| `collision.bad-state` | 409 | the collision is already resolved, or a brake command would be cancelled | "Automatic braking stays on until the collision is resolved." | warn | AC-005-08 |
| `auth.required` | 401 | at any step: not signed in, or the session ended | sent to sign in | info |  |
| `auth.forbidden` | 403 | the role or region may not do this | "You cannot do this for that region." | warn, with who and what | AC-005-08 |
| `internal` | 500 | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `collision.threatened` | `collisions` | when a threatened collision is detected, after the save commits | 1 | traffic-monitoring |
| `collision.resolved` | `collisions` | when it ends | 1 | traffic-monitoring |
