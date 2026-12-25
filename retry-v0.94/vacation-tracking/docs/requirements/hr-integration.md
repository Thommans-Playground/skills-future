# HR integration

The application exchanges data with the company's other systems: employee data in from HR's legacy systems, leave
summaries out to internal systems.

```mermaid
flowchart LR
  L["HR legacy systems"] -- "employees and changes, daily" --> A["Vacation tracking"]
  A -- "alert on a bad record" --> SA["System administrator"]
  O["Other internal systems"] -- "ask for a summary" --> A
```

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-023 | The system shall take in, from HR's legacy systems, new employees, leavers, and changes to an employee's site or approving manager. | Must | Approved | REQ-011, CTX-009 |
| FR-024 | If a record from HR's legacy systems cannot be read or names an unknown site or manager, then the system shall leave that employee unchanged and alert the system administrator. | Must | Approved | REQ-011, REQ-015 |
| FR-025 | The system shall answer an authorised internal system's request for an employee's leave summary: their balance of each leave type and their approved leave from the first day of the previous calendar year onwards. | Should | Approved | REQ-010, CTX-011 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-004 | Freshness of employee data | A change made in HR's legacy systems is in the application by 07:00 the next working day | integration test with a dated change; the feed's run log in the pilot | Must | Approved | REQ-011, CTX-009 |
| NFR-005 | Speed of the summary service | 95% of summary requests are answered within 1 second | load test at the expected call rate (OPEN-009, OPEN-012) | Should | Approved | REQ-010, CTX-011 |

## Requests

### REQ-010: Leave summary for other systems

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md), item 10.

> A web service lets other internal systems ask for any employee's leave summary.

**Story:** As the owner of another internal system, I want to ask for an employee's leave summary, so that my system
does not keep its own copy of leave (assumed).

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| A staffing system asks for an employee who left last month | us | adopted | AC-010-06 |
| An unknown system asks: refused, nothing about the employee returned | us | adopted | AC-010-03 |

### REQ-011: Employee data from HR legacy systems

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md), item 11.

> The application reads employee information, and changes to it, from HR's legacy systems.

**Story:** As an HR clerk, I want new staff, leavers and manager changes to reach the application from our HR systems,
so that nobody keys them in twice (assumed).

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| An employee's approving manager changes while a request waits: it moves to the new manager | us | adopted | AC-009-09 |
| An employee leaves with an approved request after their last day | us | later: waits for OPEN-014 | OPEN-014 |

### REQ-015: Run and look after the application

From the "who runs it" question, 2026-12-25 (assumed answer); the brief names system administrators but says
nothing about running the application.

> System administrators start and stop the application, back it up and restore it, keep its logs, and are told when
> it fails.

**Story:** As a system administrator, I want to be told when the HR feed or e-mail fails and to restore the data after
a fault, so that leave keeps working without HR noticing (assumed).

## Out of scope

- Writing back to HR's legacy systems: the feed is one way, in (assumed).

## Open questions

- OPEN-003: which leave data HR keys in and which comes from the legacy systems
- OPEN-009: which systems may ask for a summary, and may it show sick leave
- OPEN-012: how many users and calls, for the speed targets
- OPEN-014: what happens to a leaver's approved leave after their last day

## Asked

Nobody could be asked; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Time budget: how often is the HR feed read, and by when must a change be in? | once each night, in by 07:00 the next working day | assumed: nightly, by 07:00 → NFR-004 |
| 2026-12-25 | What happens to a record the feed cannot read? | leave the employee unchanged, alert the system administrator | assumed: unchanged, alert → FR-024 |
| 2026-12-25 | When an approving manager changes, where do waiting requests go? | to the new manager | assumed: to the new manager → example |
| 2026-12-25 | Who runs it (starts and stops, backs up and restores, keeps logs, is told of failures)? | system administrators in IT | assumed: system administrators → REQ-015, CTX-012, NFR-010, NFR-011, NFR-012 |
| 2026-12-25 | What does the summary hold? | balances per leave type and approved leave in the window; no reasons | assumed: balances and approved leave → FR-025; whether sick leave shows stays OPEN-009 |
| 2026-12-25 | Summary speed? | 95% within 1 second | assumed: 95% within 1 second → NFR-005 |

## Dropped

| ID | What it said | Why dropped | Date |
|---|---|---|---|
