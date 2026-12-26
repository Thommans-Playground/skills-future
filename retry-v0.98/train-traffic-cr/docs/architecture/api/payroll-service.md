---
uid: 01a2b00f-b383-7a75-b6cf-99e40fd80e47
type: architecture
service: payroll-service
contract: services/payroll-service/openapi.yaml (not written yet)
updated: 2026-12-26
status: draft
---

# payroll-service: endpoints and errors

The OpenAPI file will be the contract and win on any difference; it does not exist yet. Data: [data](../data/payroll.md). Reached only through the payroll gateway (I17, I18), never the traffic gateway. Added by [CR-001](../../changes/CR-001-payroll.md).

## Operations

| Operation | Method and path | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `signOn` | `POST /spells` | UC-009 step 2 | train crew member, self | 201, the open spell | no: send an `Idempotency-Key` |
| `signOff` | `POST /spells/current/sign-off` | UC-009 step 5 | train crew member, self | 200, the closed spell and its hours | no: send an `Idempotency-Key` |
| `closeSpell` | `POST /spells/{id}/close` | UC-009 *b | payroll officer | 200, the closed spell | yes |
| `startPayRun` | `POST /pay-runs` | UC-010 step 3 | payroll officer | 201, the calculated pay run | no: send an `Idempotency-Key` |
| `showPayRun` | `GET /pay-runs/{id}` | UC-010 step 4 | payroll officer | 200, totals and lines | yes |
| `releasePayRun` | `POST /pay-runs/{id}/release` | UC-010 step 6 | payroll officer | 200, released | yes |
| `discardPayRun` | `POST /pay-runs/{id}/discard` | UC-010 5a | payroll officer | 200, discarded | yes |

## Errors

Every error is a Problem Details body with a stable `code`; the console picks its message by `code`.

| Code | Status | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|---|
| `spell.already-open` | 409 | signing on with a spell open | "You are already signed on since <time>." | info | AC-009-05 |
| `spell.none-open` | 409 | signing off with no spell open | "You are not signed on." | info | AC-009-05 |
| `spell.end-before-start` | 400 | closing a spell with an end before its start | "The end must be after the start." | info | AC-009-03 |
| `payrun.already-run` | 409 | a pay run of the period exists | "Payroll for this period has already been run." | info | AC-010-04 |
| `payrun.period-not-ended` | 409 | the period has not ended | "This pay period has not ended yet." | info | AC-010-03 |
| `payrun.no-rate` | 409 | a staff member has no pay terms | "No pay terms for staff <number>." | warn | AC-010-03 |
| `payrun.open-spells` | 409 | spells of the period are still open | "Close the open work spells first: <names>." | info | AC-010-06 |
| `payrun.released` | 409 | releasing or discarding a released run | "This pay run has already been released." | info | AC-010-10 |
| `auth.required` | 401 | at any step: not signed in, or the session ended | sent to sign in | info |  |
| `auth.forbidden` | 403 | the role may not do this | "Only train crew sign on here." or "Only payroll officers can run payroll." | warn, with who and what | AC-009-05, AC-010-07 |
| `internal` | 500 | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

None: payroll publishes nothing to the traffic broker (NFR-012).
