# Leave requests

Employees ask for leave, the rules check it at once, and their approving manager decides where approval is needed.

```mermaid
flowchart LR
  EM["Employee"] -- "asks, withdraws, cancels, sees" --> R["Leave request"]
  R -- "checked by" --> RU["Leave rules"]
  R -- "waits for" --> MG["Approving manager"]
  MG -- "approves or refuses" --> R
  R -- "e-mails" --> M["Company e-mail"]
```

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-001 | The system shall let an employee ask for leave of one leave type (vacation, sick leave or personal time) for a period of whole or half days. | Must | Approved | REQ-001 |
| FR-002 | When an employee submits a leave request, the system shall check it against the leave rules for the employee's site and the leave type. | Must | Approved | REQ-002, CTX-002 |
| FR-003 | If the leave rules refuse a request, then the system shall tell the employee, in plain words, each rule the request breaks. | Must | Approved | REQ-002, REQ-012 |
| FR-004 | When the leave rules accept a request from an employee who needs approval, the system shall put it before the employee's approving manager. | Must | Approved | REQ-003 |
| FR-005 | When the leave rules accept a request from an employee who needs no approval, the system shall approve it at once. | Must | Approved | REQ-003 |
| FR-006 | The system shall show a manager the requests waiting for their decision. | Must | Approved | REQ-003 |
| FR-007 | The system shall let the approving manager approve or refuse a waiting request, with an optional comment. | Must | Approved | REQ-003 |
| FR-008 | If a request includes a day more than eighteen months after today, then the system shall refuse it. | Must | Approved | REQ-004 |
| FR-009 | The system shall show an employee their own requests, with their status, from the first day of the previous calendar year onwards. | Must | Approved | REQ-004 |
| FR-010 | The system shall show an employee their balance of each leave type. | Must | Approved | REQ-001 |
| FR-011 | The system shall let an employee withdraw their own request while it waits for a decision. | Must | Approved | REQ-013 |
| FR-012 | The system shall let an employee cancel their own approved request before its first day. | Must | Approved | REQ-013 |
| FR-013 | When a request starts waiting for a manager, the system shall e-mail that manager a link to decide it. | Must | Approved | REQ-005, CTX-010 |
| FR-014 | When a request's status changes, the system shall e-mail the employee the new status. | Must | Approved | REQ-005, CTX-010 |
| FR-015 | If a request has waited for its manager for two working days, then the system shall remind the manager by e-mail, once each working day. | Could | Approved | REQ-014 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-001 | Ease of use | At least 9 of 10 first-time employees submit a vacation request, unaided, within 3 minutes | usability test with 10 employees who have not seen the application | Must | Approved | REQ-012, CTX-001 |
| NFR-002 | Speed of the rules check | 95% of submitted requests show the rules' result within 2 seconds | load test at the expected peak (OPEN-012) | Must | Approved | REQ-002, CTX-005 |
| NFR-003 | E-mail promptness | 95% of approval and status e-mails are handed to the company e-mail service within 5 minutes of the change | read the activity log and the e-mail service's log in the pilot | Should | Approved | REQ-005, CTX-010 |

## Requests

### REQ-001: Manage my own leave

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md), item 1.

> Each employee manages their own vacation, sick leave and personal time off in a web application, without having to
> know the company's or their local site's leave policy.

**Story:** As an employee, I want to ask for and follow my own vacation, sick leave and personal time off, so that I
do not need to know the leave policy or chase my managers (assumed).

**Why:** staff split across several projects and managers, so managers lose track of their leave.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| An employee asks for a half day of personal time on a Friday afternoon | us | adopted | AC-001-08 |
| An employee off sick records two past days of sick leave on their return | us | later: waits for OPEN-005 | OPEN-005 |

### REQ-002: Rules check each request

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md), item 2.

> Each leave request is checked by rules that can be changed, instead of by an HR clerk. HR leaves the request chain.

**Story:** As an HR lead, I want each leave request checked against the company and site rules automatically, so that
no clerk has to check it and the employee hears back sooner (assumed).

**Why:** today the clerk's check after the manager's approval can take days.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| Ten vacation days asked with six left: refused, "You have 6 vacation days left; this request needs 10" | us | adopted | AC-001-05 |
| A request overlapping one of the employee's own approved requests: refused | us | adopted | AC-001-05 |
| A request on a site's closed period (a blackout): refused, naming the period | us | adopted | AC-001-05 |
| A request with too little notice for the site's rule: refused, naming the notice needed | us | adopted | AC-001-05 |

### REQ-003: At most one manual approval

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md), item 3.

> A leave request needs at most one manual approval, by the employee's immediate manager. Manager approval is
> optional, and some senior staff need none.

**Story:** As an employee, I want my request decided by at most my immediate manager, so that I know within a day or
two whether I can go (assumed).

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| A manager refuses with the comment "Release week; please move it a week later" | us | adopted | AC-002-04 |
| A manager opens the e-mail link for a request the employee has already withdrawn | us | adopted | AC-002-05 |

### REQ-004: How far back and ahead

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md), item 4.

> People can see requests back to the start of the previous calendar year, and can request leave up to a year and a
> half ahead.

**Story:** As an employee, I want to see last year's and this year's leave and plan up to eighteen months ahead, so
that I can plan long trips early (assumed).

### REQ-005: E-mail on approval and status change

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md), item 5.

> E-mail asks a manager for approval, and tells the employee when a request's status changes.

**Story:** As a manager, I want an e-mail when a request waits for me, and as an employee, an e-mail when mine changes,
so that neither of us has to keep checking the application (assumed).

### REQ-012: Easy to use

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md), item 12.

> The overriding goal: it must be easy to use.

**Story:** As an employee, I want to ask for leave without training or help, so that I use the application rather
than e-mailing my manager (assumed).

### REQ-013: Withdraw or cancel my request

Suggested by the [product plan](../product/plan.md)'s story map, 2026-12-25; nobody asked for it in the brief.

> An employee withdraws a request that still waits for a decision, or cancels an approved one, when their plans
> change.

**Story:** As an employee, I want to take back a request when my plans change, so that my balance and my manager's
view stay right (assumed).

### REQ-014: Remind a manager who has not answered

Suggested by the [product plan](../product/plan.md)'s story map, 2026-12-25, from OPEN-006; nobody asked for it in
the brief.

> A manager who has not decided a waiting request is reminded.

**Story:** As an employee, I want my manager reminded when my request has waited too long, so that I am not left
without an answer (assumed).

## Out of scope

- Changing a request after it is submitted: the employee withdraws it and asks again (assumed, see Asked).
- Cancelling leave that has already started: HR corrects the balance instead (assumed, see Asked).
- A mobile app: the brief says the intranet portal.

## Open questions

- OPEN-001: which manager approves when an employee has several
- OPEN-002: who may skip approval, and who decides
- OPEN-005: is sick leave asked for ahead or recorded after
- OPEN-006: what happens when a manager does not answer
- OPEN-008: who approves for an absent manager
- OPEN-012: how many users, for the speed targets

## Asked

Nobody could be asked; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Leave in whole days, half days or hours? | whole and half days | assumed: whole and half days → FR-001 |
| 2026-12-25 | May an employee change a submitted request? | no: withdraw and ask again | assumed: no, withdraw and ask again → left out, to keep one path through the rules check |
| 2026-12-25 | May an employee withdraw a waiting request, and cancel an approved one? | yes, before its first day | assumed: yes, before its first day → FR-011, FR-012 |
| 2026-12-25 | May leave already started be cancelled by the employee? | no: HR corrects it | assumed: no → left out, HR adjusts the balance (FR-016) |
| 2026-12-25 | May a manager add a comment to a decision? | optional comment | assumed: optional → FR-007 |
| 2026-12-25 | Remind a manager who has not answered? | yes, after two working days, daily, no automatic approval | assumed: yes, after two working days, daily → FR-015; OPEN-006 stays open |
| 2026-12-25 | Find by what you set: can an employee list their requests by leave type and status? | yes | assumed: yes → FR-009 (example) |
| 2026-12-25 | Ease of use: what fit criterion? | 9 of 10 first-time employees within 3 minutes | assumed: 9 of 10 within 3 minutes → NFR-001 |
| 2026-12-25 | Speed of the rules check? | 95% within 2 seconds | assumed: 95% within 2 seconds → NFR-002 |
| 2026-12-25 | Time budget for e-mails? | handed over within 5 minutes | assumed: 95% within 5 minutes → NFR-003 |

## Dropped

| ID | What it said | Why dropped | Date |
|---|---|---|---|
