# Payroll

Pay every member of staff each pay period, with train crew paid from the time they actually spend on duty.

```mermaid
flowchart LR
  TC["Train crew member"] -- "signs on and off duty" --> D["Crew duties"]
  D -- "hours, overtime" --> R["Pay run"]
  PC["Payroll clerk"] -- "keeps pay details, corrects duties" --> D
  PC -- "checks, releases" --> R
  R -- "payments" --> B["Bank"]
  R -- "payslips" --> S["Staff"]
```

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-045 | The system shall let a train crew member sign on duty, naming the trains they will crew, and sign off duty, and shall keep each duty with its sign-on and sign-off times. | Must | Draft | REQ-015, OPEN-020 |
| FR-046 | The system shall let a payroll clerk correct a duty's times or trains, or add a duty that was never signed, only by adding a record that gives a reason and names the duty it corrects, if any; the earlier duty stays as it was. | Should | Draft | REQ-015 |
| FR-047 | The system shall work out each train crew member's hours on duty for each day and each week of a pay period, split into normal hours and overtime hours: those beyond 8 in a day, and those beyond 40 in a week. | Must | Draft | REQ-015, OPEN-021 |
| FR-048 | The system shall flag to the payroll clerk each duty not signed off within the set limit and each duty naming a train it could not check. | Should | Draft | REQ-015 |
| FR-049 | The system shall let a payroll clerk keep each staff member's pay details: whether they are train crew, their pay basis (hourly or salaried), their rate, their bank account and their deductions. | Must | Draft | REQ-014, OPEN-022, OPEN-023 |
| FR-050 | The system shall work out every staff member's pay for each two-week pay period: normal hours at their rate and overtime hours at 1.5 times their rate, or their salary for the period, less their deductions, giving gross and net pay. | Must | Draft | REQ-014, REQ-015, CTX-014, OPEN-023 |
| FR-051 | The system shall let a payroll clerk check a pay period's pay run and release it, refusing release while any of its duties is flagged and not settled; only on release shall it send the payments to the bank and issue each staff member a payslip showing their hours, overtime, gross pay, deductions and net pay. | Must | Draft | REQ-014, CTX-017 |
| FR-052 | The system shall let a payroll clerk correct pay already released only by an adjustment in a later pay run that names the pay run it corrects. | Should | Draft | REQ-014 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-019 | Isolation from safety | With a pay run for every member of staff in progress, and again with the payroll service stopped, every time budget (NFR-001 to NFR-007, NFR-014) is still met, and no safety function waits on payroll | load test of the region's peak with a full pay run, then with payroll stopped; the layer check shows no safety hexagon calls payroll | Must | Draft | REQ-014, NFR-009, CTX-009 |
| NFR-020 | Pay run time | A pay run for 6,000 staff is worked out within 2 hours of the payroll clerk starting it (assumed), so the payments reach the bank by its cut-off (OPEN-023) | timed run on a copy of a full pay period | Must | Draft | REQ-014, CTX-014 |
| NFR-021 | Confidentiality of pay | A staff member's pay details, pay and duties are shown only to payroll clerks, and a crew member's duties also to that crew member; bank accounts are stored encrypted and shown masked; every view and change is logged with who and when | access tests for every role; a review of the store and the log after a test pay run | Must | Draft | REQ-014, CTX-008, OPEN-025 |
| NFR-022 | Pay accuracy | Every gross and net amount in a pay run equals the amount worked out by hand from the same duties and pay details, to the cent, on a test set holding every overtime case; and pay runs in parallel with the old payroll for at least two pay periods show no difference that is not explained (OPEN-027) | the hand-worked test set; the parallel-run comparison | Must | Draft | REQ-014, REQ-015, CTX-016 |

## Requests

### REQ-014: Take over payroll

Asked by the customer, 2026-12-25, in a change request. From the [note](../notes/2026-12-25-payroll-change-request.md); runs as [CR-001](../changes/CR-001-payroll.md).

> Take over payroll processing for all staff, about 6,000 paid every two weeks, because the machine payroll runs on is
> no longer made and its failure would stop staff being paid. Payroll must never get in the way of running the trains
> safely. It must be in service within 18 months, when the old machine's support ends.

**Story:** As the railway operator, I want this system to pay our staff, so that pay does not stop when the old payroll machine fails.

**Why:** the old machine's support contract ends in 18 months (CTX-015).

### REQ-015: Pay train crew from the hours they actually work

Asked by the customer, 2026-12-25, in the same change request. From the [note](../notes/2026-12-25-payroll-change-request.md).

> Work out train crew pay (about 2,500 of the staff) from the hours they actually worked, overtime included, rather
> than from paper timesheets. Overtime is paid at 1.5 times the normal rate after 8 hours in a day or 40 hours in a
> week. The customer says the system already knows which crews are planned for each train.

**Story:** As a payroll clerk (assumed), I want each train crew member's hours taken from the time they were actually on duty, so that pay is right without paper timesheets (assumed).

**Why:** the system does not know which crews are planned for each train (crew rostering is out of scope), so hours
come from duty sign-on and sign-off; OPEN-020.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| 10 hours on duty on a Monday: 8 normal, 2 overtime | us | adopted | AC-016-02 |
| Five days of 8.5 hours: 2.5 hours overtime by the day; the 40 normal hours that remain give no weekly overtime | us | adopted | AC-016-02 |
| Six days of 8 hours: no daily overtime; 8 hours of weekly overtime | us | adopted | AC-016-02 |
| A duty from 22:00 to 07:00 counts to the day it started: 9 hours, 1 of them overtime | us | adopted | AC-016-02 |
| A crew member forgets to sign off: the duty is flagged, and the pay run is not released until it is settled | us | adopted | AC-015-05, AC-016-03 |

## Out of scope

- Crew rostering: which crew is planned for which train stays out of scope (context); OPEN-020 asks whether it is wanted.
- Hiring, contracts and other personnel records beyond pay details.
- Tax and other returns to authorities, until OPEN-023 says which are needed.

## Open questions

- OPEN-019: payroll in this system or beside it
- OPEN-020: crews are not known; is duty sign-on enough
- OPEN-021: overtime detail
- OPEN-022: how the other staff are paid
- OPEN-023: deductions, returns, bank, payslips
- OPEN-024: the 18-month date against the plan
- OPEN-025: personal data
- OPEN-027: cut-over and parallel runs

## Asked

No one could be asked in this run: each question was settled with its recommended answer.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Payroll is outside the system's boundary: widen it, or decline and feed a separate payroll? | widen it on purpose, as a capability apart from the safety functions; keep the alternative open | assumed: widen it → CTX-016, NFR-019, OPEN-019 |
| 2026-12-25 | A new capability file for payroll? | yes: no existing capability fits | assumed: yes → REQ-014 |
| 2026-12-25 | The system does not know crews: where do hours worked come from? | crew sign on and off duty, naming their trains | assumed: duty sign-on and sign-off → FR-045, OPEN-020 |
| 2026-12-25 | Who corrects a wrong or missing duty? | the payroll clerk, by adding a correction with a reason | assumed: the payroll clerk → FR-046 |
| 2026-12-25 | Does an hour over 8 in a day also count toward the 40 in a week? | no: never counted twice | assumed: no → RULE-016, OPEN-021 |
| 2026-12-25 | Which day does a duty crossing midnight belong to? | the day it started | assumed: the day it started → RULE-016, OPEN-021 |
| 2026-12-25 | How long may a duty stay open before it is flagged? | 14 hours (a suggestion) | assumed: a set limit, 14 hours to start → FR-048 |
| 2026-12-25 | How are staff who are not train crew paid? | salaried, or hourly at their rate | assumed: salaried or hourly → FR-049, OPEN-022 |
| 2026-12-25 | Who releases a pay run, and when are payments sent? | a payroll clerk, after checking; payments go only on release | assumed: the payroll clerk → FR-051 |
| 2026-12-25 | How is pay already released corrected? | an adjustment in a later pay run | assumed: an adjustment → FR-052 |
| 2026-12-25 | How long may a pay run take? | 2 hours for 6,000 staff (a suggestion) | assumed: 2 hours → NFR-020 |
| 2026-12-25 | How is pay shown correct before the old machine goes? | hand-worked test set and two parallel pay periods | assumed: both → NFR-022, OPEN-027 |
| 2026-12-25 | Must payroll meet 99.99% and run as a pair, as every capability does? | as written for now; the customer to say | assumed: unchanged → OPEN-026 |
