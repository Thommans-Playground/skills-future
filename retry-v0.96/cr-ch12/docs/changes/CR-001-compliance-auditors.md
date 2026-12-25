---
id: CR-001
uid: 01a2adcf-83ac-7308-8538-163cb9eab434
type: change-request
title: Compliance auditors look at every leave request, seven years back, and change nothing
status: done
changes: [CTX-001, Employee, LeaveRequest, ManagerDecision, Override, REQ-016, FR-026, FR-027, NFR-014, CTX-013, UC-013]
work_item:
usecases: [UC-013, UC-001]
size: XXL
computed_size: XXL
depth: L
decision:
requested_by: compliance team
date: 2026-12-25
---

# CR-001: Compliance auditors

## What changes

| Record | Now | Will say |
|---|---|---|
| CTX-001 | users are employees, managers, HR clerks and system administrators | also about 5 compliance auditors |
| [Employee](../ontology/staff/employee.md) | `roles`: HR clerk, system administrator | also compliance auditor; `sources` gain FR-026, FR-027 |
| [LeaveRequest](../ontology/leave/leave-request.md), [ManagerDecision](../ontology/leave/manager-decision.md), [Override](../ontology/leave/override.md) | `sources` without the auditor's view | `sources` gain FR-026, FR-027 (meaning unchanged) |
| [Who may do what](../requirements/access.md) | five roles; nobody may look at everyone's requests | a sixth role, Compliance auditor, granted by a system administrator; one new action, "look at any leave request", `all, read only`; `—` in every other cell |
| [System-wide requirements](../requirements/system.md), Data table | requests kept "at least from the previous calendar year"; employees "while employed, then unknown" | both kept at least seven years after the leave's last day (NFR-014) |
| [Context](../requirements/context.md) diagram | no auditor | Compliance auditor looks at leave requests |
| Architecture: [overview](../architecture/overview.md), [hexagons](../architecture/hexagons.md), [API](../architecture/api/vacation-tracking.md), [leave data](../architecture/data/leave.md), [staff data](../architecture/data/staff.md) | no auditor; retention OPEN-010 | a read-only port and two read operations for auditors; role value `compliance-auditor`; seven-year retention; an index for searching by date |
| New: REQ-016, FR-026, FR-027, NFR-014, CTX-013 | | the request, find and see any request, what each shows, how long it is kept, and the regulators' seven years |
| New: [UC-013](../usecases/UC-013-review-leave-for-compliance/README.md) | | Review leave for compliance, with its criteria and diagrams |

## Why

The compliance team must show regulators that leave follows labour law and company policy, and regulators can ask up
to seven years back ([note](../notes/2026-12-25-compliance-auditors.md), IN-UNK-014).

## Impact

From `trace.py CTX-001 NFR-007 NFR-013 FR-009 FR-022 REQ-009 OPEN-010` and `change_size.py`, then by reading the
records for the words the change uses (auditor, employee number, retention, role):

| Rests on it | Needs | Why |
|---|---|---|
| NFR-001, NFR-009, AC-001-14, UC-001 (below CTX-001) | nothing | they are about employees asking for leave; adding auditors to the users does not change them |
| [UC-001 plan](../usecases/UC-001-request-leave/plan.md) (approved) | a `CR-` log entry, no step change | named by `change_size.py` through CTX-001; read against it, no step changes |
| NFR-007 (server checks every action against the access matrix) | nothing in its text; one test per new matrix cell | the new column and row are proved by UC-013's criteria |
| NFR-013 (sick leave shown as "absent" to all others) | nothing | auditors are "everyone else", so they see "absent" until OPEN-015 is answered |
| FR-009, RULE-003, UC-004 (what an employee sees and may ask for) | nothing | they bound the employee's own view and requests, not what is kept |
| FR-021, FR-022, RULE-008, UC-012 (the activity log) | nothing | the decision and override, with who and when, are already kept on the request; auditors do not search the log (assumed, Asked) |
| [Employee](../ontology/staff/employee.md) `hrNumber`; UC-010, UC-008 find by employee number | nothing | the employee number already exists; FR-027 shows it. Reuse of numbers is OPEN-017 |
| [ManagerDecision](../ontology/leave/manager-decision.md), [Override](../ontology/leave/override.md) | `sources` only | they already hold who, when and why |
| [Audit context](../ontology/audit/README.md) "only HR and administrators read it" | nothing | still true |
| [Principles](../architecture/principles.md) P4 "show the least" | nothing | it is what keeps sick leave "absent" for auditors |
| [Interfaces](../architecture/interfaces.md) | nothing | auditors come in through the browser in the portal, row I1 |
| `needs:` and build order | UC-013 needs UC-001 | the order changes only by the new use case; `order.py` redraws it |
| OPEN-010 | narrowed | seven years answers part of it; beyond that and the log stay open |
| Other approved plans (UC-002 to UC-012) | nothing | no step reads the roles list, the retention or the new port |

Not checked: there is no code or test yet. Depth L asks for reviewer agents and research: neither was available in
this run (no agent tool, no web).

## Size

`change_size.py CTX-001 Employee LeaveRequest ManagerDecision Override --json` gave **XXL**, depth L:

- Employee, LeaveRequest, ManagerDecision, Override are agreed
- 4 records rest on them: AC-001-14, NFR-001, NFR-009, UC-001
- the ontology: Employee, LeaveRequest, ManagerDecision, Override
- an interface or API contract: `docs/architecture/api/vacation-tracking.md`
- 2 contexts: leave, staff
- the architecture: `docs/architecture/overview.md`
- an approved plan changes: UC-001's plan; its log needs a `CR-` entry

## Decision

Decided: approved (assumed: yes) · by: nobody could be asked; the recommended answer is assumed · date: 2026-12-25 · reason: the size XXL and its reasons as listed; no other size proposed

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Go ahead with CR-001 at size XXL, depth L? | yes | assumed: yes → Decision |

## Timeline

| Date | Step | What | Where |
|---|---|---|---|
| 2026-12-25 | requested | compliance auditors look at every leave request, seven years back, and change nothing | IN-UNK-014, [note](../notes/2026-12-25-compliance-auditors.md) |
| 2026-12-25 | assessed | size XXL, 5 agreed records and 6 pages changed, 6 records added | `change_size.py` |
| 2026-12-25 | approved | size XXL, assumed yes: nobody could be asked | Decision |
| 2026-12-25 | changed | REQ-016, FR-026, FR-027 added (Draft); NFR-014 added (Draft) and the Data table's kept-for column; CTX-001 changed, CTX-013 added, context diagram; access matrix: Compliance auditor role, column and row (page now draft) | commit `d7f31fb` |
| 2026-12-25 | changed | Employee: compliance auditor role, employee number in the definition (now draft); LeaveRequest, ManagerDecision, Override: `sources` only (meaning unchanged, still approved) | commit `7cfcb8c` |
| 2026-12-25 | changed | hexagons, overview, API, leave data, staff data (each now draft): `leave.ReviewLeave`, two read operations, `review.bad-query`, role value, seven-year retention, indexes | commit `dfc9bbf` |
| 2026-12-25 | changed | UC-013 added (draft) with 11 criteria and 5 diagrams; use case overview, index and dependency graph; UC-001 plan log entry, no step changed | commit `45979f7` |
| 2026-12-25 | done | every record in `changes:` changed; `check.py` Broken 0; nothing is approved: REQ-016, FR-026, FR-027, NFR-014 Draft, UC-013 and Employee draft, wait for the customer | `check.py` |
