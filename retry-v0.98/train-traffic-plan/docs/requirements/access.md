---
updated: 2026-12-26
status: draft
---

# Who may do what

One matrix for the system. Read with [context](context.md) for the actors and [system](system.md) for the qualities.
Each cell is a promise: it needs a criterion in the use case it names. The roles are assumed (OPEN-008).

## Roles

| Role | Who holds it | How they get it | How the system knows | From |
|---|---|---|---|---|
| Traffic planner | plans a region's traffic | granted by the operator, per region | the role and region on their sign-in | REQ-003 |
| Dispatcher | runs a region's live traffic | granted by the operator, per region | the role and region on their sign-in | REQ-001, REQ-006, REQ-007 |
| Maintenance engineer | maintains trains | granted by the operator | the role on their sign-in | REQ-008 |
| Driver | drives one train | assigned to the train for a journey | the train's onboard computer | REQ-007 |

## What each role may do

`all` = every record; `own` = only records of their own region; `—` = refused.

| Use case or action | Traffic planner | Dispatcher | Maintenance engineer | Driver | Criterion |
|---|---|---|---|---|---|
| Submit a region's traffic plan | own | — | — | — | AC-002-01, AC-002-03 |
| Approve a train's route | — | own | — | — | AC-003-04, AC-003-11 |
| See the trains of a region | own | own | — | — | AC-004-01, AC-004-06 |
| Order a train to stop in a threatened collision | — | own | — | — | AC-005-04, AC-005-08 |
| See a train's onboard state | — | own | all | — | AC-006-03, AC-006-06 |
| Record a maintenance job | — | — | all | — | AC-008-01 |
| See a train's maintenance history | — | own | all | — | AC-008-02, AC-008-05 |

## What "own" means

| Record | A planner or dispatcher owns it when |
|---|---|
| Traffic plan, route, train position | it is for their region |
| Threatened collision | either train is in their region |

## Refusals

- Not signed in: nothing is shown and nothing is accepted.
- Signed in, wrong role or another region: refused, and the refusal is logged with who and when.
- The back end checks every input; a hidden control is a convenience, never the check.

## Open questions

- OPEN-008: who the users are
