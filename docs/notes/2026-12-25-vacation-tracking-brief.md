---
uid: 01a2ab09-a414-7585-af5a-6c13095aa821
type: note
date: 2026-12-25
with: [HR lead, IT lead]
about: Brief for a vacation tracking web application in the intranet
---

# Vacation tracking brief

## As restated

1. Each employee manages their own vacation, sick leave and personal time off, without having to know company or site leave policy. (HR and IT leads)
2. A flexible set of rules checks each leave request, in place of the HR clerk.
3. At most one manual approval, by the immediate manager; some senior staff need none.
4. Employees see requests back to the previous calendar year and request up to a year and a half ahead.
5. E-mail asks a manager for approval and tells the employee when a request's status changes.
6. The system keeps an activity log of every transaction.
7. HR and system administrators can override anything the rules refuse; each override is logged.
8. Managers award personal leave time directly, within limits the system sets.
9. A web service lets other internal systems ask for any employee's leave summary.
10. Employee information and its changes come from HR's legacy systems.
11. HR still enters and updates employees' leave data.
12. The system must be easy to use: the overriding goal.
13. Context: part of the intranet portal, its single sign-on, existing hardware and middleware.

## To check

- **Vague:** "flexible rules" (item 2): who writes them, depending on what? Unsettled: OPEN-001.
- **Loose end:** "some senior staff need none" (item 3): who decides? Unsettled: OPEN-002.
- **Vague:** "sick leave" (item 1): asked ahead, or recorded after? Unsettled: OPEN-003.
- **Contradiction:** items 10 and 11 both feed employee data: which owns balances? Unsettled: OPEN-004.
- **Risk:** item 7 lets system administrators override HR rules: separation of duties. Unsettled: OPEN-005.
- **Loose end:** cancelling a request, and a manager who never answers. Unsettled: OPEN-006.
- **Vague:** "easy to use" (item 12): a fit criterion for `/vbench:requirements`.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | File the brief as a note, 12 requests, the context and 6 open items? | file it | file it |
| 2026-12-25 | Which pain is most like yours? | waiting days for an answer | not answered: every reading unconfirmed |
| 2026-12-25 | Approve FR-001 to FR-020, NFR-001 to NFR-005 and REQ-013 to REQ-016? | approve all | approve all |

## Impact

No records existed to compare with. Nothing checked.

## Follow-through

| Item | Kind | Filed as | Touches | Next | Done so far |
|---|---|---|---|---|---|
| 1 | Ask | REQ-001 | | ontology | requirements |
| 2 | Ask | REQ-002 | | ontology | requirements |
| 3 | Ask | REQ-003 | | ontology | requirements |
| 4 | Ask | REQ-004 | | ontology | requirements |
| 5 | Ask | REQ-005 | | ontology | requirements |
| 6 | Ask | REQ-006 | | ontology | requirements |
| 7 | Ask | REQ-007 | | ontology | requirements |
| 8 | Ask | REQ-008 | | ontology | requirements |
| 9 | Ask | REQ-009 | | ontology | requirements |
| 10 | Ask | REQ-010 | | ontology | requirements |
| 11 | Ask | REQ-011 | | ontology | requirements |
| 12 | Ask | REQ-012 | | ontology | requirements |
| 13 | Context | requirements/context.md | REQ-001 | ontology | requirements |
| To check | Open item | OPEN-001 to OPEN-006 | REQ-002, REQ-003, REQ-007, REQ-010, REQ-011 | decide | |
