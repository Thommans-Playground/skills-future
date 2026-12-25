---
updated: 2026-12-25
status: approved
---

# Who may do what

One matrix for the system. Read with [context](context.md) for the actors and [system](system.md) for the security
NFRs. Each cell is a promise: the Criteria column names the use case and the criteria that prove it.

## Roles

| Role | Who holds it | How they get it | How the system knows | From |
|---|---|---|---|---|
| Employee | every member of staff in HR's records | from HR's legacy systems | the portal session names a person the HR feed knows | REQ-001, CTX-009 |
| Manager | an employee who is someone's approving manager | named as approving manager in HR's records | the HR feed's approving manager link | REQ-003, CTX-009 |
| HR clerk | HR staff who keep leave data | granted by a system administrator | a role kept in the application | REQ-006 |
| System administrator | IT staff who run the application | granted by another system administrator | a role kept in the application | REQ-007, REQ-015 |
| Internal system | another company system allowed to ask for summaries | registered by a system administrator | its own service credential | REQ-010 |

One person may hold several roles: every manager and HR clerk is also an employee. Nobody acts on their own request
as manager, HR clerk or administrator (assumed; see the Asked table in [leave administration](leave-administration.md)).

## What each role may do

`all` = every record; `own` = only their own; `team` = the employees they approve for; `—` = refused.

| Action | Employee | Manager | HR clerk | System administrator | Internal system | Criteria |
|---|---|---|---|---|---|---|
| Ask for leave, see requests and balance | own | own | own | own | — | UC-001, UC-004: AC-001-01, AC-004-06 |
| Withdraw or cancel a request | own | own | own | own | — | UC-003: AC-003-08 |
| Decide a waiting request | — | team, never own | — | — | — | UC-002: AC-002-06 |
| Award personal time | — | team, never own | — | — | — | UC-006: AC-006-05 |
| Override a refusal | — | — | all, never own | all, never own | — | UC-005: AC-005-06, AC-005-09 |
| Adjust a balance; mark needing no approval | — | — | all, never own | — | — | UC-008: AC-008-07 |
| Change the leave rules | — | — | all | — | — | UC-007: AC-007-11 |
| Search the activity log | — | — | all | all | — | UC-012: AC-012-05, AC-012-06 |
| Ask for a leave summary | — | — | — | — | all | UC-010: AC-010-03 |

## What "own" and "team" mean

| Record | An employee owns it when | A manager's team holds it when |
|---|---|---|
| LeaveRequest | it is for them | it is for an employee whose approving manager they are |
| Balance | it is theirs | (never: managers see only requests) |

## Refusals

- Not signed in: sent to the portal's sign-in (NFR-006; AC-001-10, AC-002-10, AC-004-07).
- Signed in, wrong role or not theirs: "You cannot do this." for an action; a record that is not theirs is answered
  as not found, so its existence does not leak.
- The server checks every call (NFR-007). A hidden button is a convenience, never the check.

## Open questions

- OPEN-008: may someone approve for an absent manager
