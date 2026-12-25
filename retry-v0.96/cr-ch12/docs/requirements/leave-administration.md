# Leave administration

HR clerks, system administrators and managers keep leave right: balances, who needs approval, the rules, overrides,
awards, and the activity log that records all of it. Compliance auditors look at every request, and change nothing.

```mermaid
flowchart LR
  HR["HR clerk"] -- "balances, no-approval mark, rules" --> D["Leave data"]
  HR -- "overrides a refusal" --> R["Leave request"]
  SA["System administrator"] -- "overrides a refusal" --> R
  MG["Manager"] -- "awards personal leave" --> D
  D & R -- "every change" --> LOG["Activity log"]
  HR & SA -- "search" --> LOG
  AU["Compliance auditor"] -. "looks at, read only" .-> R
```

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-016 | The system shall let an HR clerk adjust an employee's balance of a leave type, with a reason. | Must | Approved | REQ-006 |
| FR-017 | The system shall let an HR clerk mark an employee as needing no manager approval, or remove the mark. | Must | Approved | REQ-003 |
| FR-018 | The system shall let an HR clerk or a system administrator override the leave rules' refusal of a request, with a reason. | Should | Approved | REQ-007 |
| FR-019 | The system shall let a manager award personal time to an employee they approve for, within the award limits in the leave rules. | Should | Approved | REQ-008 |
| FR-020 | The system shall let an HR clerk change the leave rules of a site or of the whole company, taking effect for requests submitted from the date the change takes effect, without a software release. | Must | Approved | REQ-002, CTX-002 |
| FR-021 | The system shall record in the activity log every change to a leave request, balance, award, rule, approval mark or override, with who made it, when, and the values before and after. | Must | Approved | REQ-009 |
| FR-022 | The system shall let an HR clerk or a system administrator find activity log entries by employee, by request and by date range. | Must | Approved | REQ-009 |
| FR-026 | The system shall let a compliance auditor find any employee's leave requests, at every site and including employees who have left, by employee number or name, by site and by the dates the leave covers. | Must | Draft | REQ-016, CTX-013 |
| FR-027 | The system shall show a compliance auditor, for each leave request, the employee's name and employee number, the leave type, the days, the status, the rules broken if the rules refused it, the manager's decision with who made it and when, and any override with who made it, in which role, when and why. | Must | Draft | REQ-016, CTX-013 |

## Non-functional requirements

None of this capability's own: the log's integrity, how long leave is kept (NFR-014) and that auditors only read
(NFR-007, through [the access matrix](access.md)) are system-wide, in [system.md](system.md).

## Requests

### REQ-006: HR keeps leave data

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md), item 6.

> HR still enters and updates employees' leave data.

**Story:** As an HR clerk, I want to enter and correct an employee's leave data, so that their balances are right
when the rules check a request (assumed).

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| HR adds 2 vacation days carried over from last year, reason "carry-over approved by HR lead" | us | adopted | AC-008-02 |
| HR takes back 1 day for leave taken but never requested | us | adopted | AC-008-03 |

### REQ-007: Override a rule refusal

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md), item 7.

> HR and system administrators can override anything the rules refuse, and each override is logged.

**Story:** As an HR clerk or system administrator, I want to let through a request the rules refused, so that a
justified exception does not wait for a rule change (assumed).

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| HR lets through a vacation request that takes the balance to minus 2 days, for a family emergency | us | adopted | AC-005-02 |
| An override of a request the employee has since withdrawn | us | adopted | AC-005-05 |

### REQ-008: Award personal leave

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md), item 8.

> Managers can award personal leave time directly, within limits the system sets.

**Story:** As a manager, I want to give an employee extra personal time off directly, so that I can reward extra effort
without asking HR (assumed).

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| A manager awards 1 day of personal time for weekend release work | us | adopted | AC-006-01 |
| An award that would pass the yearly award limit for that employee: refused, naming the limit | us | adopted | AC-006-03 |

### REQ-009: Activity log

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md), item 9.

> An activity log records every transaction.

**Story:** As an HR lead, I want every change to leave kept in a log, so that I can show who did what when a decision
is questioned (assumed).

### REQ-016: Compliance auditors

Asked by the compliance team, 2026-12-25. From the [change request](../notes/2026-12-25-compliance-auditors.md),
IN-UNK-014; changed through [CR-001](../changes/CR-001-compliance-auditors.md).

> Our compliance team must show regulators that the leave people take follows labour law and company policy. A small
> group of auditors (about 5) gets access to every vacation request in the company, for all employees and all sites.
> They see each request, what was decided, who decided it and when, and any refusals that were overridden. They match
> each request to the same person in the other HR systems by employee number. Auditors only look: they never change,
> approve or cancel anything. Regulators can ask about leave up to 7 years back, so auditors see that far back.

**Story:** As a compliance auditor, I want to look at any leave request in the company, with its decision and any
override, back seven years, so that I can show regulators that leave follows labour law and company policy.

"Every vacation request" is read as every leave request, of every leave type (assumed, see Asked); sick leave shows
as "absent" (NFR-013) until OPEN-015 is answered.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| An auditor finds employee number 1042's requests from 2021 to 2027 and sees each manager's decision | us | adopted | AC-013-01, AC-013-02 |
| A request approved at once because the employee needs no approval: shown as approved with no approving manager | us | adopted | AC-013-03 |
| A request the rules refused and HR let through, with the clerk, the time and the reason | us | adopted | AC-013-02 |
| An employee who left three years ago: their requests are still found | us | adopted | AC-013-01 |
| An auditor tries to approve, cancel or override a request: refused, nothing changes | us | adopted | AC-013-06 |
| Export of the results for a regulator | common in audit tools, unverified | later | OPEN-019 |

## Out of scope

- Managers changing balances other than by an award: only HR adjusts balances (assumed, see Asked).
- System administrators adjusting balances or rules: they override and run the system, HR keeps the data (assumed).
- Deleting a rule: a rule is retired from a date, so old requests can still be explained (assumed).
- Compliance auditors searching the activity log, exporting, or changing anything: they look at leave requests only
  (assumed, see Asked; export is OPEN-019).

## Open questions

- OPEN-002: who decides which employees need no approval
- OPEN-003: which leave data HR keys in and which comes from the legacy systems
- OPEN-004: the limits on awarded personal leave
- OPEN-007: who keeps the leave rules, and when a change applies to requests already made
- OPEN-010: how long leave records are kept after seven years, and how long the log is kept
- OPEN-015: may auditors see sick leave as sick leave
- OPEN-016: are leave records from before go-live brought in
- OPEN-017: is an employee number ever reused
- OPEN-018: may an auditor still manage their own leave
- OPEN-019: export, and a record of what auditors looked at

## Asked

Nobody could be asked; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Who marks an employee as needing no approval? | HR clerk, per employee | assumed: HR clerk, per employee → FR-017; OPEN-002 stays open |
| 2026-12-25 | After an override, does the request still go to the manager? | yes, as if the rules had accepted it | assumed: yes → FR-018, FR-004 |
| 2026-12-25 | Who keeps the leave rules? | HR clerks, per site and company-wide | assumed: HR clerks → FR-020; OPEN-007 stays open |
| 2026-12-25 | Does a rule change apply to requests already made? | no: only to requests submitted after it takes effect | assumed: no → FR-020 |
| 2026-12-25 | Where are the award limits kept? | in the leave rules, set by HR | assumed: in the leave rules → FR-019; the figures stay OPEN-004 |
| 2026-12-25 | Roles and delegation: can one person be both an employee and an HR clerk or manager? | yes; nobody decides or overrides their own request | assumed: yes, never on their own request → FR-018, FR-007 (example) |
| 2026-12-25 | Can an award be taken back? | HR adjusts the balance; the manager cannot | assumed: HR adjusts → FR-016 |
| 2026-12-25 | Find by what you set: can the log be searched by employee, request and date? | yes | assumed: yes → FR-022 |
| 2026-12-25 | CR-001: is the change new, a change or a removal? | new requirements, with changes to the access matrix, the context, retention and Employee's roles | assumed: new, through CR-001 → REQ-016 |
| 2026-12-25 | "Every vacation request": vacation only, or every leave type? | every leave type, sick leave shown as "absent" (NFR-013) | assumed: every leave type, sick leave "absent" → FR-026, OPEN-015 |
| 2026-12-25 | Find by what: employee number, name, site, dates? | all four; the employee number is how they match other HR systems | assumed: all four → FR-026 |
| 2026-12-25 | Do auditors also search the activity log? | no: the decision and override, with who and when, are on the request | assumed: no → left out, FR-022 unchanged |
| 2026-12-25 | Seven years from what? | from the leave's last day | assumed: from the leave's last day → NFR-014 |
| 2026-12-25 | Who grants the auditor role? | a system administrator, as for HR clerks | assumed: a system administrator → access matrix |
| 2026-12-25 | May an auditor still manage their own leave as an employee? | yes, never as an auditor | assumed: yes → access matrix; OPEN-018 |
| 2026-12-25 | Export, and record what auditors look at? | no to both for now | assumed: no → left out; OPEN-019 |
| 2026-12-25 | Priority of FR-026, FR-027 and NFR-014? | Must: a legal duty | assumed: Must → FR-026, FR-027, NFR-014 |
| 2026-12-25 | Approve REQ-016, FR-026, FR-027 and NFR-014? | yes | not asked: left Draft |

## Dropped

| ID | What it said | Why dropped | Date |
|---|---|---|---|
