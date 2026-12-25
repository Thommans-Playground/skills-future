---
id: UC-013
uid: 01a2add3-473f-7e9f-bd17-400a55552ce3
type: usecase
title: Review leave for compliance
level: user-goal
actor: Compliance auditor
secondary_actors: [PortalSignOn]
contexts: [leave, staff]
concepts: [LeaveRequest, ManagerDecision, Override, RuleBreach, LeaveType, LeavePeriod, Employee, Site]
extends:
needs: [UC-001]
requirement: [REQ-016]
realises: [FR-026, FR-027, NFR-014, NFR-007, NFR-013, NFR-006]
status: draft
---

# UC-013: Review leave for compliance

## Goal

A compliance auditor finds any leave request in the company, up to seven years back, and sees what was decided, who
decided it and when, and any override, with the employee number that matches the person in HR's other systems. They
change nothing.

**Trigger:** a regulator's question, or the compliance team's own check, about an employee, a site or a period.

## Preconditions

- The actor is signed in and holds the compliance auditor role.

## Analysis

Diagrams: [analysis class diagram](diagrams/uc-013-analysis-class.puml) · [robustness](diagrams/uc-013-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `reviewLeaveRequests(employee, site, from, to, page)` | 1–2 | the actor is a compliance auditor; at least one filter is given | none: matching LeaveRequest records of any employee and site, leavers included, newest first, 50 a page, each with the employee's name and employee number, site, leave type (sick leave as "absent"), period, days and status | AC-013-01, AC-013-04, AC-013-05, AC-013-07, AC-013-08, AC-013-09, AC-013-10 |
| `showReviewedRequest(requestId)` | 3–4 | the actor is a compliance auditor | none: the request with its RuleBreach list, its ManagerDecision (outcome, who with employee number, when, comment) or "approved at once", and its Override (who, role, when, reason) | AC-013-02, AC-013-03, AC-013-04 |

## Design

In the [leave hexagon](../../architecture/hexagons.md#leave), through the driving port `leave.ReviewLeave`.
Diagrams: [design sequence](diagrams/uc-013-design-sequence.puml) · [design class diagram](diagrams/uc-013-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the search and the request asked for | `ReviewLeaveService` | application | controller | it is the use case |
| allow only compliance auditors, and nothing but reading | `AccessPolicy` | domain | mechanism: who may do what | NFR-007 |
| refuse a search with no filter or a range that ends before it starts | `ReviewQuery` | domain | information expert | keeps the answer bounded |
| find employees by employee number, name or site, leavers included; give names and employee numbers | `leave.StaffDirectory` | port | indirection | staff owns employees |
| read requests by employee and dates, with decision and override | `leave.LeaveRequests` (query only here) | port | mechanism: keeping | no save is called |
| show sick leave as "absent" to anyone but the employee, their manager and HR | `LeaveRequest.shownTo(role)` | domain | information expert | NFR-013 |
| report a refusal | `Refused(code, message)` | application | mechanism: refusals | |
| the session | `staff.SignedInUser` | port | mechanism: sign-in | NFR-006 |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing: a read |
| What else runs at the same time? | every other use case may change a request while an auditor reads (UC-002 decides, UC-003 withdraws or cancels, UC-005 overrides, UC-009's nightly feed withdraws a leaver's waiting requests or moves them to a new manager); the auditor sees what is committed when each page is read, so the detail may be newer than the list |
| How consistent is it? | one read per page |
| What if a part crashes mid-way? | nothing changes |
| What does the actor see while waiting? | the first page at once; seven years of requests make the table large, how large is OPEN-012 |
| What does it cost? | an index on the request's first day and on the employee's site (data pages) |
| Pattern and decision | none |

## Main success scenario

1. The compliance auditor opens "Leave review" and gives an employee number or name, a site, a date range, or
   several of these.
2. The system shows the matching leave requests of every leave type, at every site and including employees who have
   left, newest first, 50 to a page: the employee's name and employee number, site, leave type, period, days and
   status.
3. The auditor picks a request.
4. The system shows the request: the employee's name and employee number, leave type, period, days, status, when it
   was submitted, each rule it broke if the rules refused it, the manager's decision with its outcome, who made it
   (name and employee number), when and the comment, and any override with who made it, in which role, when and why.
5. The auditor goes back to the list, pages on, or searches again.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-013-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. Give filters"] --> S2["2. Matching requests, newest first"]
  S2 --> S3["3. Pick a request"] --> S4["4. Request, decision, override"] --> S5["5. Back or search again"]
  S1 -- "1a. no filter" --> E1a["Give an employee, a site or dates."]
  S1 -- "1b. range ends before it starts" --> E1b["The range cannot end before it starts."]
  S1 -- "1c. unknown employee number" --> E1c["No employee has that number."]
  S2 -- "2a. none match" --> E2a["No requests match."]
  S2 -- "2b. sick leave" --> E2b["Shown as absent"]
  S4 -- "4a. no approval needed" --> E4a["Approved at once: no approval needed."]
```

## Extensions

- **1a.** No filter is given: "Give an employee, a site or dates."
- **1b.** The date range ends before it starts: "The range cannot end before it starts."
- **1c.** No employee has the employee number given: "No employee has that number."
- **2a.** No request matches: "No requests match."
- **2b.** A request is sick leave: its leave type shows as "absent" (NFR-013; whether auditors may see more is
  OPEN-015).
- **4a.** The request was approved at once because the employee needs no approval: in place of a manager's decision
  the auditor sees "Approved at once: no approval needed."

### At any step

- **\*a.** The portal session has ended: sent to the portal's sign-in.
- **\*b.** The actor is not a compliance auditor: "You cannot do this."
- **\*c.** A compliance auditor tries to change anything (approve, refuse, withdraw or cancel someone's request,
  override, award, adjust a balance, change a rule) or to search the activity log: "You cannot do this.", and nothing
  changes. The page offers no way to change.

## Postconditions

- On success and on failure: nothing has changed.

## Business rules

- No `RULE-` applies: what auditors may do is the [access matrix](../../requirements/access.md) (NFR-007), how long
  requests are kept is NFR-014, and sick leave is hidden by NFR-013.
- This use case changes no state, so it has no state diagram.

## Acceptance criteria

In [UC-013.feature](UC-013.feature).

## Open questions

- OPEN-015: may auditors see sick leave as sick leave
- OPEN-016: are leave records from before go-live brought in
- OPEN-017: is an employee number ever reused
- OPEN-019: export, and a record of what auditors looked at
- OPEN-012: how many requests seven years will hold

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting point: nothing exists for UC-013; REQ-016 is Draft; start from step 1? | yes | assumed, not asked: yes |
| 2026-12-25 | A new use case, or an extension of UC-012? | new: the goal is to read requests, not log entries, and the actor differs | assumed, not asked: new |
| 2026-12-25 | Find by what you set: employee number, name, site, dates? | yes, as FR-026 says | assumed, not asked: yes |
| 2026-12-25 | Also filter by leave type and status? | no: not asked for; the list shows both | assumed, not asked: no, left out |
| 2026-12-25 | Limit the date range, as the log does (one year)? | no: regulators ask across years; the list is paged | assumed, not asked: no |
| 2026-12-25 | Show sick leave as sick leave to auditors? | no, as "absent" (NFR-013) | assumed, not asked: no; OPEN-015 |
| 2026-12-25 | Export the results? | no: not asked for | assumed, not asked: no; OPEN-019 |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-013 first? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve UC-013? | yes | not asked: left draft |
