---
uid: 01a2abd3-8fe9-7e9a-8dc6-0ffc4c1d3082
type: architecture
service: vacation-tracking
contract: not written yet; the OpenAPI file comes with the service scaffold
updated: 2026-12-25
status: draft
---

# Vacation tracking: endpoints and errors

The OpenAPI file, once written, is the contract and wins on any difference. This page says why each operation exists
and what each failure means. Data: [leave](../data/leave.md), [leave policy](../data/leave-policy.md),
[staff](../data/staff.md), [audit](../data/audit.md).

## Operations

| Operation | Method and path | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `submitLeaveRequest` | `POST /leave-requests` | UC-001 step 2 | employee, own | 201 with the request, `Pending`, `Approved` or `RuleRefused` and its breaches | yes, by `submitKey` |
| `listWaitingRequests` | `GET /leave-requests?waitingFor=me` | UC-002 step 1 | manager, team | 200, a page | yes |
| `decideLeaveRequest` | `POST /leave-requests/{id}/decision` | UC-002 step 3 | manager, team, never own | 200 | yes, for the same decision |
| `withdrawLeaveRequest` | `POST /leave-requests/{id}/withdrawal` | UC-003 step 3 | employee, own | 200 | yes |
| `cancelLeaveRequest` | `POST /leave-requests/{id}/cancellation` | UC-003 1a | employee, own | 200 | yes |
| `viewMyLeave` | `GET /me/leave?year=` | UC-004 steps 1, 3 | employee, own | 200, requests and balances | yes |
| `overrideRefusal` | `POST /leave-requests/{id}/override` | UC-005 step 3 | HR clerk, system administrator, never own | 200 | yes |
| `awardPersonalTime` | `POST /employees/{id}/awards` | UC-006 step 3 | manager, team, never own | 201 | yes, by `awardKey` |
| `listRules` | `GET /policies/{scope}/rules` | UC-007 step 1 | HR clerk | 200 | yes |
| `addRule` | `POST /policies/{scope}/rules` | UC-007 step 3 | HR clerk | 201 | yes, by `ruleKey` |
| `changeRule` | `PUT /policies/{scope}/rules/{id}` | UC-007 3a | HR clerk | 200 | yes |
| `retireRule` | `POST /policies/{scope}/rules/{id}/retirement` | UC-007 3b | HR clerk | 200 | yes |
| `adjustBalance` | `POST /employees/{id}/balances/{type}/{year}/adjustments` | UC-008 step 3 | HR clerk, never own | 201 | yes, by `adjustmentKey` |
| `setApprovalMark` | `PUT /employees/{id}/approval-mark` | UC-008 3a | HR clerk, never own | 200 | yes |
| `getLeaveSummary` | `GET /summaries/{hrNumber}` | UC-010 step 1 | internal system | 200, a LeaveSummary | yes |
| `searchActivityLog` | `GET /activity-log?employee=&request=&from=&to=` | UC-012 step 1 | HR clerk, system administrator | 200, a page | yes |
| `reviewLeaveRequests` | `GET /review/leave-requests?employee=&site=&from=&to=` | UC-013 step 2 | compliance auditor, all, read only | 200, a page of requests with employee number, status, decision and override | yes |
| `showReviewedRequest` | `GET /review/leave-requests/{id}` | UC-013 step 4 | compliance auditor, all, read only | 200, the request with its rules result, decision and override, each with who and when | yes |
| `showRequestForm` | `GET /leave-requests/new` | UC-001 step 1 | employee, own | 200, leave types and days left | yes |
| `showRequest` | `GET /leave-requests/{id}` | UC-002 step 2 | manager, team | 200, the request with balance after and overlaps | yes |
| `listRefusedRequests` | `GET /leave-requests?status=RuleRefused&employee=` | UC-005 step 1 | HR clerk, system administrator | 200, a page | yes |
| `showAwardForm` | `GET /employees/{id}/awards/new` | UC-006 step 1 | manager, team | 200, days left and award room | yes |
| `findEmployeeLeave` | `GET /employees?query=` | UC-008 step 1 | HR clerk | 200, a page with balances and mark | yes |

Lists are paged the same way everywhere: `page` from 1, `size` up to 100, and the reply carries `total`. The HR feed
(UC-009) and reminders (UC-011) are started by the scheduler, not over HTTP.

## Errors

Every error is a Problem Details body (RFC 9457) with a stable `code`. Criteria are those in each use case's
`.feature` file.

| Code | Status | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|---|
| `auth.required` | 401 | at any step: no portal session, it expired, or it names an employee who is `Left` | sent to the portal's sign-in | info | AC-001-10, AC-002-10, AC-004-07, AC-009-03 |
| `auth.forbidden` | 403 | the role may not do this, or it is their own request; a compliance auditor trying any change | "You cannot do this." | warn, with user and action | AC-005-06, AC-007-11, AC-008-07, AC-012-05, AC-013-06, AC-013-07 |
| `leave-request.not-found` | 404 | no such request, or not theirs | "We could not find that request." | info | AC-002-06, AC-003-08, AC-006-05 |
| `leave-request.invalid` | 400 | a field fails validation; `errors[]` names each | the message beside each field | info | AC-001-07, AC-005-04, AC-006-04, AC-008-04 |
| `leave-request.no-longer-waiting` | 409 | decide or withdraw a request that is not `Pending` | "This request is no longer waiting for a decision." | info | AC-002-05, AC-003-06 |
| `leave-request.already-approved` | 409 | withdraw an `Approved` request | "This request is already approved. Cancel it instead." | info | AC-003-03 |
| `leave-request.started` | 409 | cancel on or after the first day | "Leave that has started cannot be cancelled. Ask HR to correct it." | info | AC-003-04 |
| `leave-request.not-refused` | 409 | override a request the rules did not refuse | "Only a request the rules refused can be overridden." | info | AC-005-05 |
| `leave-request.changed` | 409 | someone saved the request first (version) | "This request has just changed. Look again." | info | AC-003-06 |
| `award.over-limit` | 409 | an award past the award limit | "This award would pass the limit of <n> days a year for this employee." | info | AC-006-03 |
| `rule.in-force` | 409 | change a rule in force | "A rule in force cannot be changed. Retire it and add a new one from the date you want." | info | AC-007-07 |
| `rule.retired` | 409 | change or retire a retired rule | "This rule is retired." | info | AC-007-07 |
| `summary.unknown-caller` | 401 | an unregistered system asks | nothing about the employee | warn | AC-010-03 |
| `leave-request.no-approver` | 409 | UC-001 4b, UC-005 4b: no approving manager on record | "We cannot find your approving manager. Please contact HR." | warn | AC-001-09 |
| `rule.clash` | 409 | UC-007 3c: a rule of the same kind and leave type is in force on the same days | "This clashes with <rule>, in force from <date>. Retire it first, from the day before." | info | AC-007-04 |
| `rule.invalid` | 400 | UC-007 3d, 3e: a date in the past, or values that do not fit the kind | the message beside each field | info | AC-007-05 |
| `rule.changed` | 409 | UC-007 \*c: another clerk saved the policy first | "These rules have just changed. Look again." | info | AC-007-07 |
| `balance.changed` | 409 | UC-006 \*c, UC-008 \*c: the balance was saved first by someone else | "This balance has just changed. Look again." | info | AC-008-09 |
| `employee.not-found` | 404 | UC-010 1b: no employee has that number; UC-013 2c, the same for an auditor's search | not found; to an auditor "No employee has that number." | info | AC-010-03, AC-013-08 |
| `review.bad-query` | 400 | UC-013 2a, 2b: no filter, or a range that ends before it starts | "Give an employee, a site or dates." or "The range cannot end before it starts." | info | AC-013-08 |
| `log.bad-query` | 400 | UC-012 1a, 1b: no filter, or a range over a year | "Give an employee, a request or dates." or "Search at most one year at a time." | info | AC-012-03 |
| `employee.unknown-reference` | none: not over HTTP | UC-009 2a: an HR record names an unknown site or manager, or cannot be read | nothing; kept in the feed's run log, and the system administrator is alerted | warn | AC-009-04 |
| `internal` | 500 | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

- "Not yours" answers 404 for a leave request, so its existence does not leak (access.md).
- A rules refusal is not an error: `submitLeaveRequest` answers 201 with status `RuleRefused` and its breaches, because
  the request is kept for a possible override.

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `leave-request.status-changed` | in-process outbox | after each LeaveRequest move commits | 1 | leave's e-mail sender |
| `employee.changed` | in-process outbox | after the HR feed commits a change | 1 | leave |

## Open questions

- OPEN-009: which internal systems may call `getLeaveSummary`
