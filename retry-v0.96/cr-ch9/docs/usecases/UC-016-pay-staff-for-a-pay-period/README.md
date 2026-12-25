---
id: UC-016
uid: 01a2add9-8957-73bc-b53c-cb29b401bc8d
type: usecase
title: Pay staff for a pay period
level: user-goal
actor: Payroll clerk
secondary_actors: [Bank]
contexts: [payroll]
concepts: [PayRun, Payslip, PayPeriod, WorkedHours, StaffMember, CrewDuty, Bank, PayRunReleased]
extends:
needs: [UC-015]
requirement: [REQ-014, REQ-015]
realises: [FR-047, FR-049, FR-050, FR-051, FR-052, NFR-019, NFR-020, NFR-021, NFR-022]
status: draft
---

# UC-016: Pay staff for a pay period

## Goal

Every member of staff is paid once, and correctly, for a two-week pay period: train crew from their duties with
overtime by RULE-016, other staff from their pay details; the payroll clerk released it, the bank paid it, and each
person has a payslip. Added by [CR-001](../../changes/CR-001-payroll.md).

**Trigger:** A pay period has ended (every two weeks).

## Preconditions

- The payroll clerk is signed in with the payroll role.
- The pay period has ended, and no pay run of it is Released or Paid.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is
kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-016-analysis-class.puml) · [robustness](diagrams/uc-016-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `keepStaffMember(staffId, details)` | 1a | the caller is a payroll clerk | the staff member Active with the details; logged | AC-016-13, AC-016-14 |
| `startPayRun(period)` | 1-2 | the period has ended; none of it Released or Paid | a Calculated run with a payslip for every Active staff member; flagged duties listed | AC-016-01, AC-016-02, AC-016-06, AC-016-13 |
| `showPayRun(payRunId)` | 3 | the caller is a payroll clerk | none: a query; the run's payslips, bank accounts masked, and its flagged duties | AC-016-12 |
| `releasePayRun(payRunId)` | 4-5 | the run is Calculated; no flagged duty of the period unsettled | the run Released; payments sent by run ID; payslips issued; PayRunReleased sent | AC-016-03, AC-016-04 |
| `bankConfirmed(payRunId)` | 6 | the run is Released | the run Paid | AC-016-05, AC-016-08 |
| `addAdjustment(staffId, amount, correctsRunId)` | 6b | the caller is a payroll clerk | an adjustment in the next run naming the run it corrects; the released run unchanged | AC-016-09 |

## Design

The classes that do the work, each in the core, a port or an adapter of the payroll hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-016-design-sequence.puml) · [design class diagram](diagrams/uc-016-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive start, release, adjustments and pay details | PayRunService | application | controller | it is the use case |
| split duties into normal and overtime hours | HoursCalculator | domain service | pure fabrication | RULE-016 spans many duties and two weeks |
| work out each payslip | PayCalculator | domain service | pure fabrication | rate, hours, salary and deductions from several roots |
| hold payslips; refuse a release with flagged duties; refuse change once released | PayRun | domain | information expert, creator | it holds its state and payslips (RULE-018) |
| keep pay runs, duties, staff | `payroll.PayRunStore`, `payroll.DutyStore`, `payroll.StaffStore` | port | mechanism: keeping | decided once |
| send payments, once per run | `payroll.Bank` via `bank-link` | port | anti-corruption layer | the run ID makes a resend safe |
| issue payslips | `payroll.Payslips` | port | adapter | delivery not chosen (OPEN-023) |
| publish PayRunReleased | `payroll.Events` | port | mechanism: messaging | decided once |
| log every release, change and view | `operations.Log` | port | mechanism: the log | decided once |
| refuse and say why | PayRunService | application | mechanism: refusals | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1a pay details | core | `payroll.Staff`, `payroll.StaffStore` | `console/payroll`, `store` |
| 1-3 start and check | core | `payroll.PayRuns`, `payroll.DutyStore`, `payroll.StaffStore`, `payroll.PayRunStore` | `console/payroll`, `store` |
| 4-5 release | core | `payroll.PayRuns`, `payroll.Bank`, `payroll.Payslips`, `payroll.Events` | `console/payroll`, `bank-link`, `payslip-out`, `messaging` |
| 6 confirmation | core | `payroll.BankInbox`, `payroll.PayRunStore` | `bank-link`, `store` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing is locked: a run reads the period's duties as they stand; a duty corrected after the run was calculated marks the run stale, and release asks for a recalculation (3a). |
| What else runs at the same time? | Crew sign on and off (UC-015) for the next period: the run reads only its own, ended period. A correction of this period's duties (UC-015 5a) can land during checking: 3a. A second clerk starting the same period: the second is refused by the run's version and the released-period guard. Every rail use case runs meanwhile on its own nodes; the run is computed in batches on payroll's nodes only (NFR-019). Backups (UC-014 *b) copy the payroll store with the others (FR-053). |
| How consistent is it? | One transaction per pay run with its payslips; the release and its outbox entry for the bank in one transaction, so payments are sent once and only after the release commits. |
| What if a part crashes mid-way? | A calculation is redone; a release is committed or not; a bank send is retried by the run ID, which the bank pays once (6a). |
| What does the actor see while waiting? | The run's progress; the run is ready within 2 hours for 6,000 staff (NFR-020). |
| What does it cost? | About 6,000 payslips each two weeks; one payment file per run. |
| Pattern and decision | Transactional outbox for the bank send; append-only pay runs and adjustments (RULE-018). |

## Main success scenario

1. The payroll clerk starts the pay run for the pay period that has just ended.
2. The system works out each train crew member's hours by day and week from their duties, split into normal and overtime hours (RULE-016), and each staff member's payslip: normal hours at their rate and overtime at 1.5 times their rate, or their salary for the period, less their deductions; it keeps the run as Calculated and lists any flagged duties of the period.
3. The clerk opens the run, checks the payslips and settles each flagged duty (UC-015 5a).
4. The clerk releases the pay run.
5. The system marks the run Released, sends the payments to the bank under the run's ID, issues each staff member's payslip, and publishes PayRunReleased.
6. The bank confirms the payments; the system marks the run Paid.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-016-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [PayRun lifecycle](../../ontology/payroll/diagrams/pay-run-states.puml) · [this use case's view of PayRun](diagrams/uc-016-state.puml)

```mermaid
flowchart TD
  S1["1. Start the run"] --> S2
  S2["2. Hours, overtime, pay; Calculated"] --> S3
  S3["3. Check; settle flags"] --> S4
  S4["4. Release"] --> S5
  S5["5. Released; bank; payslips"] --> S6
  S6["6. Bank confirms; Paid"]
  S1 -- "1a. pay details" --> E1a["clerk adds or changes them first"]
  S1 -- "1b. already released" --> E1b["refused: already released"]
  S3 -- "3a. a duty or detail changes" --> E3a["recalculated; old run Discarded"]
  S4 -- "5a. flags left" --> E5a["refused: settle the flagged duties"]
  S6 -- "6a. no confirmation by cut-off" --> E6a["clerk alerted; resent by run ID"]
  S6 -- "6b. pay found wrong later" --> E6b["adjustment in the next run"]
```

## Extensions

- **1a.** A staff member joins, or their pay details change: before the run, the clerk adds or changes their pay details (train crew or not, hourly or salaried, rate, bank account, deductions); the system keeps them, logged, for every run not yet released.
- **1b.** A pay run of the period is already Released or Paid: the system refuses: "Pay for this period is already released".
- **3a.** A duty of the period is corrected, or pay details change, after the run was calculated: the system marks the run stale; the clerk recalculates; the earlier run is Discarded and a new Calculated run replaces it.
- **5a.** A duty of the period is still flagged and not settled: the system refuses the release: "Settle the flagged duties first: 3 left"; the run stays Calculated.
- **6a.** The bank does not confirm by its cut-off, or refuses the file: the system alerts the payroll clerk; the run stays Released; the clerk resends, under the same run ID, which the bank pays once.
- **6b.** Pay is found wrong after release: the clerk adds an adjustment for the staff member to the next pay run, naming the run it corrects; the released run is not changed: "A released pay run cannot be changed; add an adjustment to the next pay run".

### At any step

- **\*a.** Someone without the payroll role tries a step: refused, and logged: "Only a payroll clerk runs payroll".
- **\*b.** The trains keep running while a pay run is worked out, released and paid: no safety function waits on payroll, and their time budgets hold (NFR-019).
- **\*c.** Bank accounts are shown masked, and every view and change of pay details, payslips and runs is logged with who and when (NFR-021).

## Postconditions

- On success: every Active staff member is paid once for the period, by a run that is never changed, with a payslip.
- On any failure: no payment leaves before release; a released run stays as released; nothing is paid twice.

## Business rules

- RULE-016: overtime after 8 hours a day or 40 a week, never counted twice, at 1.5 times the rate.
- RULE-018: one released run per period; never changed; corrected by a later adjustment.

## Acceptance criteria

In [UC-016.feature](UC-016.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| 10 hours on a Monday: 8 normal, 2 overtime | REQ-015 | adopted | AC-016-02 |
| Five days of 8.5 hours: 2.5 overtime by the day, no weekly overtime | REQ-015 | adopted | AC-016-02 |
| Six days of 8 hours: 8 hours of weekly overtime | REQ-015 | adopted | AC-016-02 |
| A duty from 22:00 to 07:00 counts to the day it started | REQ-015 | adopted | AC-016-02 |
| A forgotten sign-off holds the release until settled | REQ-015 | adopted | AC-016-03 |

## Open questions

- OPEN-021: overtime detail
- OPEN-022: how the other staff are paid
- OPEN-023: deductions, bank format and cut-off, payslip delivery
- OPEN-027: parallel runs before cut-over

## Asked

No one could be asked in this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Who starts the run: the clerk, or a timer at the period's end? | the clerk, so the period's flags are looked at | assumed, not asked |
| 2026-12-25 | Keeping pay details: its own use case, or a step before the run? | a step (1a) for now | assumed, not asked |
| 2026-12-25 | Can a released run be reopened? | no: an adjustment in a later run (RULE-018) | assumed, not asked |
| 2026-12-25 | Life check: can a staff member, a pay run or a payslip be removed? | out: kept as the law says (OPEN-025) | assumed, not asked: life_out [remove] |
| 2026-12-25 | Find by what you set: can payslips be found by staff member? | yes, in the run's list | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-016 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-016? | yes | not asked: left as draft |
