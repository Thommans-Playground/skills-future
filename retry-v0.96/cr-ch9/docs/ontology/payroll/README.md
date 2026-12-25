---
context: payroll
kind: generic
status: draft
---

# Payroll

Keeps staff pay details and train crew duties, works out hours and overtime, and pays every member of staff each pay
period through the bank.

**Not responsible for:** which crew is planned for which train (crew rostering is out of scope, OPEN-020); where a
train is or whether it runs safely (tracking, protection); personnel records beyond pay details.

## Why this boundary

Payroll is generic to any employer: its words (staff member, duty, pay run, payslip) carry no rail meaning, and it
changes with employment and tax law, not with traffic. Kept apart so that nothing in it can slow or stop a safety
function (NFR-019). Payroll packages and ISO 20022 payment messages draw the same line between working out pay and the
bank paying it (unverified).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [StaffMember](staff-member.md) | aggregate-root | Active → Left |
| [CrewDuty](crew-duty.md) | aggregate-root | OnDuty → SignedOff → Corrected |
| [WorkedHours](worked-hours.md) | value-object |  |
| [PayPeriod](pay-period.md) | value-object |  |
| [PayRun](pay-run.md) | aggregate-root | Calculated → Released → Paid |
| [Payslip](payslip.md) | entity |  |
| [Bank](bank.md) | external-system |  |
| [PayRunReleased](pay-run-released.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `payroll.Duty` | call | crew terminal, payroll console |
| `payroll.PayRuns`, `payroll.Staff` | call | payroll console |

No traffic context uses payroll: it is downstream of everything it reads.

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| tracking | `tracking.Positions` query | customer-supplier | check that a train a crew member names is known; never waited on (NFR-019) |
| Bank | `payroll.Bank` port | anti-corruption layer | send payments, read confirmations |
| operations | `operations.Log` | open host | every action logged, as every hexagon |

## Model

```mermaid
classDiagram
  direction LR
  class StaffMember {
    <<aggregate-root>>
  }
  class CrewDuty {
    <<aggregate-root>>
  }
  class WorkedHours {
    <<value-object>>
  }
  class PayPeriod {
    <<value-object>>
  }
  class PayRun {
    <<aggregate-root>>
  }
  class Payslip {
    <<entity>>
  }
  StaffMember "1" --> "0..*" CrewDuty : works
  CrewDuty "0..1" --> "0..1" CrewDuty : corrects
  PayRun "1" *-- "1" PayPeriod : covers
  PayRun "1" *-- "1..*" Payslip : holds
  Payslip "0..*" --> "1" StaffMember : pays
  Payslip "1" *-- "0..*" WorkedHours : counts
```

## Built as

Its own service, `payroll`, in the office zone: [hexagon](../../architecture/hexagons.md), [data](../../architecture/data/payroll.md), [operations](../../architecture/api/payroll.md).

## Rules

- [RULE-016](RULE-016-overtime-after-8-hours-a-day-or-40-a-week.md): Overtime after 8 hours a day or 40 a week
- [RULE-017](RULE-017-crew-duties-are-never-changed.md): Crew duties are never changed
- [RULE-018](RULE-018-a-released-pay-run-is-never-changed.md): A released pay run is never changed

## Asked

No one could be asked in this run: each question was settled with its recommended answer.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Payroll its own context, apart from every rail context? | yes | assumed: yes |
| 2026-12-25 | Can one person be a train engineer and a train crew member? | yes: the engineer signs on duty as crew | assumed: yes |
| 2026-12-25 | Can a payroll clerk also be a staff member who is paid? | yes, but they do not correct their own duties | assumed: yes → OPEN-025 |
| 2026-12-25 | Can a duty name more than one train? | yes: a crew may work several trains in one duty | assumed: yes, 0..* trains |
| 2026-12-25 | Can a staff member have more than one payslip in a pay run? | no: one, adjustments inside it | assumed: no |
