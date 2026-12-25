---
updated: 2026-12-25
status: draft
---

# Who may do what

One matrix for the system. Read with [context](context.md) for the actors and [system](system.md) for NFR-016 and
NFR-017. Each cell is a promise: it needs a criterion in the use case it names. Roles are assumed (nobody could be
asked); see OPEN-005.

## Roles

| Role | Who holds it | How they get it | How the system knows | From |
|---|---|---|---|---|
| User | anyone with a receiver | — | nothing: the signal is broadcast to all | CTX-001 |
| Operator | a person on the operations duty list | granted by a supervisor | signed-in console account with the operator role | REQ-002, CTX-006 |
| Supervisor | the operator leading a shift | granted by the customer's operations manager | supervisor role on the account | REQ-002 |
| Maintainer | a person who keeps ground equipment and software in service | granted by a supervisor | maintainer role on the account | REQ-005, CTX-006 |

- One person may hold the operator and maintainer roles, but may not approve a software release they prepared
  (separation of duties, RULE-012).
- A supervisor may delegate the supervisor's approvals to one named operator for one shift; the delegation and every
  approval made under it are logged (NFR-017).

## What each role may do

`all` = every record; `—` = refused.

| Use case or action | User | Operator | Supervisor | Maintainer | Criterion |
|---|---|---|---|---|---|
| Receive the navigation signal (UC-001) | all | all | all | all | AC-001-01 |
| Acknowledge and handle an alert (UC-006) | — | all | all | own equipment alerts | AC-006-02, AC-006-10 |
| Switch a satellite to manual control (UC-006) | — | all | all | — | AC-006-03, AC-006-05 |
| Open a launch campaign (UC-004); declare a satellite operational (UC-005) | — | — | all | — | AC-004-09, AC-005-07 |
| Declare a satellite failed (UC-006); order a replacement (UC-007) | — | — | all | — | AC-006-08, AC-007-03 |
| Approve a manoeuvre (UC-008) | — | — | all | — | AC-008-03, AC-008-08 |
| Retire a satellite (UC-009) | — | — | all | — | AC-009-02 |
| Restore a satellite as usable after an integrity alert (UC-003) | — | — | all | — | AC-003-06 |
| Take ground equipment out of service; return it (UC-012) | — | — | — | all | AC-012-11 |
| Approve a software release for deployment (UC-013, RULE-012) | — | under a delegation only | all, not their own | — | AC-013-05, AC-013-06, AC-013-07 |
| Take over control at the standby centre (UC-014) | — | — | all | — | AC-014-06 |

## Refusals

- A console command from an account without the role is refused, logged, and changes nothing.
- A satellite command that is not authenticated is rejected by the satellite (NFR-016).

## Open questions

- OPEN-005: which operations need a person's confirmation, and at which role
