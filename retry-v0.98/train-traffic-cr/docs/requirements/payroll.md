# Crew time and payroll

Pay the operator's staff every two weeks, with train crew paid from the hours they actually worked. Kept apart from
every traffic capability (NFR-012). Added by [CR-001](../changes/CR-001-payroll.md); all draft.

```mermaid
flowchart LR
  CM["Train crew member"] -- "signs on and off" --> WS["Work spells"]
  WS -- "hours worked" --> PR["Pay run"]
  PO["Payroll officer"] -- "starts and releases" --> PR
  PR -- "pay for each person" --> OUT["Pay, ready to be paid (OPEN-022)"]
```

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-023 | The system shall record, for each train crew member, the start and end of each spell of work they actually did, from their signing on to their signing off. | Must | Draft | REQ-018 |
| FR-024 | For each pay period, the system shall work out each train crew member's pay from the hours of their recorded work spells: hours up to 8 in a day and up to 40 in a pay week at their normal hourly rate, and each hour beyond either limit at 1.5 times that rate. | Must | Draft | REQ-018 |
| FR-025 | Every two weeks, when a payroll officer starts the pay run for the pay period, the system shall work out the pay of every staff member for that period, once each, and hold it for the payroll officer to release. | Must | Draft | REQ-017 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-013 | Time to pay | A pay run for 6,000 staff, 2,500 of them train crew with 14 days of work spells each, is worked out within 1 hour of a payroll officer starting it (the hour is assumed: OPEN-026). | Timed run on a copy of a full pay period at that size | Must | Draft | REQ-017, CTX-014 |

## Requests

### REQ-017: Take over payroll

Asked by the customer (railway operator), 2026-12-26. From the [change request](../notes/2026-12-26-payroll-change-request.md), item 2.

> The traffic management system takes over payroll processing for all staff, about 6,000 paid every two weeks, before
> the old payroll machine's support ends in 18 months.

**Story:** As the railway operator, I want the system to run our payroll, so that our staff are still paid when the
old payroll machine fails or loses its support.

**Why:** the machine is no longer made; if it fails badly nobody is paid (CTX-013).

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| A pay run is started twice for the same period | us | adopted | AC-010-04 |
| A payroll officer checks the pay before anyone is paid | us (assumed) | adopted | AC-010-05 |
| The old machine and the new one run side by side for a period, and their pay is compared | us, unverified | later | OPEN-024 |
| Tax and deductions are taken from gross pay | us | later | OPEN-022 |

### REQ-018: Pay train crew for hours actually worked

Asked by the customer (railway operator), 2026-12-26. From the [change request](../notes/2026-12-26-payroll-change-request.md), items 3 and 4.

> Train crew pay is worked out from the hours each crew member actually worked, overtime included, instead of from
> paper timesheets. Overtime is paid at 1.5 times the normal rate after 8 hours in a day or 40 hours in a week.

**Story:** As the railway operator, I want train crew paid from the hours they actually worked, so that pay is right
without paper timesheets.

**Why:** the request says the system already knows which crews are planned for each train. It does not (OPEN-019);
hours worked are recorded from each crew member's signing on and off instead (FR-023, OPEN-020).

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| 10 hours in one day: 8 at the normal rate, 2 at 1.5 | us | adopted | AC-010-02 |
| Five 8-hour days and a sixth of 6 hours in one week: 6 hours at 1.5 | us | adopted | AC-010-02 |
| A 10-hour day inside a 44-hour week: each overtime hour paid at 1.5 once, never twice (assumed) | us | adopted | AC-010-02 |
| A spell that runs past midnight | us | later | OPEN-021 |
| A crew member forgets to sign off | us | adopted | AC-009-03, AC-010-06 |
| The crew planned for a train is read from the traffic plan | the change request | rejected: no record holds crews | OPEN-019 |

## Out of scope

- Crew planning (rostering) and assigning crews to trains (OPEN-019).
- Tax, deductions, payment to the bank and payslips, until OPEN-022 is answered.
- Keeping staff records and rates up to date: taken over from the old machine (OPEN-024).

## Open questions

- OPEN-019: where crews come from
- OPEN-020: how working time is captured
- OPEN-021: overtime counted once; where a day and a week start
- OPEN-022: what payroll covers beyond gross pay
- OPEN-023: how other staff are paid
- OPEN-024: what moves from the old machine
- OPEN-026: payroll's own targets
- OPEN-028: build or buy the pay calculation

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | One capability file for crew time and payroll? | yes | assumed: yes → FR-023, FR-024, FR-025 |
| 2026-12-26 | Where do a crew member's hours come from? | their signing on and off | assumed: signing on and off → FR-023, OPEN-020 |
| 2026-12-26 | Is an hour beyond both 8 a day and 40 a week paid 1.5 once? | yes, once | assumed: once → FR-024, RULE-016, OPEN-021 |
| 2026-12-26 | Does a payroll officer release a pay run before anyone is paid? | yes | assumed: yes → FR-025 |
| 2026-12-26 | How are staff who are not train crew paid? | ask the customer | assumed: unknown → OPEN-023 |
| 2026-12-26 | How long may a pay run take? | 1 hour, a suggestion | assumed: 1 hour → NFR-013, OPEN-026 |

## Dropped

| ID | What it said | Why dropped | Date |
|---|---|---|---|
