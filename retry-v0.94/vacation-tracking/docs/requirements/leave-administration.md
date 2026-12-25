# Leave administration

HR clerks, system administrators and managers keep leave right: balances, who needs approval, the rules, overrides,
awards, and the activity log that records all of it.

```mermaid
flowchart LR
  HR["HR clerk"] -- "balances, no-approval mark, rules" --> D["Leave data"]
  HR -- "overrides a refusal" --> R["Leave request"]
  SA["System administrator"] -- "overrides a refusal" --> R
  MG["Manager"] -- "awards personal leave" --> D
  D & R -- "every change" --> LOG["Activity log"]
  HR & SA -- "search" --> LOG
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

## Non-functional requirements

None of this capability's own: the log's integrity is system-wide, in [system.md](system.md).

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

## Out of scope

- Managers changing balances other than by an award: only HR adjusts balances (assumed, see Asked).
- System administrators adjusting balances or rules: they override and run the system, HR keeps the data (assumed).
- Deleting a rule: a rule is retired from a date, so old requests can still be explained (assumed).

## Open questions

- OPEN-002: who decides which employees need no approval
- OPEN-003: which leave data HR keys in and which comes from the legacy systems
- OPEN-004: the limits on awarded personal leave
- OPEN-007: who keeps the leave rules, and when a change applies to requests already made
- OPEN-010: how long leave records and the log are kept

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

## Dropped

| ID | What it said | Why dropped | Date |
|---|---|---|---|
