---
updated: 2026-12-25
status: approved
---

# Who may do what

One matrix for the system. Read with [context](context.md) for the actors and [system](system.md) for the security
NFRs. Each cell is a promise: it needs a criterion in the use case that proves it, filled in once the use cases exist.

## Roles

| Role | Who holds it | How they get it | How the system knows | From |
|---|---|---|---|---|
| Traffic planner | plans a region's periods | granted by the system operator | signed in with the planner role | REQ-001 |
| Dispatcher | controls one or more regions from a control centre | granted by the system operator; controls a region only by taking or being handed its control | signed in with the dispatcher role; the region's controller record | REQ-002, REQ-013 |
| Train engineer | drives one train | signed on to the train's cab | the cab sign-on | REQ-007 |
| Maintenance crew | works on trains at a depot | granted by the system operator | signed in with the maintenance role | REQ-009 |
| System operator | runs the nodes, backups and logs | granted by another system operator, never self-chosen | signed in with the operator role | REQ-011 |
| Neighbouring operator | another operator's traffic system | an agreement (OPEN-008) | an authenticated link (NFR-017) | REQ-005 |

One person may hold the dispatcher role and the traffic planner role; a dispatcher may control several regions; a
region has exactly one controlling dispatcher (FR-023).

## What each role may do

`all` = every record; `own` = the regions they control, or the train they drive; `—` = refused.

| Action | Traffic planner | Dispatcher | Train engineer | Maintenance crew | System operator | Criterion |
|---|---|---|---|---|---|---|
| Build, check, publish, withdraw a traffic plan (FR-001 to FR-005) | all | read | — | — | read | AC-003-01; a refusal for other roles is not yet a criterion |
| Draw up, change, cancel a route (FR-006 to FR-010) | — | own | — | — | — | AC-004-11 |
| Acknowledge a route or an order | — | — | own | — | — | AC-004-06, AC-009-02 (the key is in the train's own cab) |
| See the regional display (FR-014, FR-016) | read | all | — | — | — | AC-002-05 |
| Take a section out of service and back (FR-017) | — | own | — | — | — | AC-006-06 |
| Hand over or accept a region's control (FR-022) | — | own | — | — | — | AC-007-04, AC-007-05 |
| Order slow, stop, hold; release (FR-027, FR-028) | — | own | — | — | — | AC-009-05, AC-010-02 |
| Accept or refuse a neighbour's train (FR-020) | — | own | — | — | — | AC-013-01; a refusal for a dispatcher of another region is not yet a criterion |
| Record or correct maintenance (FR-036, FR-037) | — | — | — | all | — | AC-012-08 |
| See maintenance history (FR-038) | — | all | own | all | — | AC-012-01 |
| See node health, take a standby out, restore (FR-040 to FR-043) | — | — | — | — | all | AC-014-03, AC-014-05 |
| Read the operator log (FR-044) | — | — | — | — | all | AC-014-08 |

## What "own" means

| Record | A dispatcher owns it when | A train engineer owns it when |
|---|---|---|
| Train route, order | the train is in a region they control | they are signed on to its cab |
| Track section | it lies in a region they control | — |

## Refusals

- Not signed in: sent to sign in.
- Signed in, wrong role or not their region: refused with "You do not control this region", and logged (NFR-018).
- The backend checks every call. A hidden control is a convenience, never the check.

## Open questions

- OPEN-017: may a dispatcher act for an engineer (stop a train) when the cab does not answer, beyond the automatic stop?
