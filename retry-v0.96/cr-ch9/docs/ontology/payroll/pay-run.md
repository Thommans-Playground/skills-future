---
name: PayRun
context: payroll
type: aggregate-root
status: draft
definition: "The pay of every member of staff for one pay period, worked out, checked and released by a payroll clerk, then paid by the bank; never changed once released."
aliases: [payroll run]
not_to_be_confused_with:
  - { name: Payslip, because: "a payslip is one person's pay inside a pay run" }
relations:
  - { verb: "covers", to: PayPeriod, from_count: "1", to_count: "1", kind: composition }
  - { verb: "holds", to: Payslip, from_count: "1", to_count: "1..*", kind: composition }
  - { verb: "is paid through", to: Bank, from_count: "0..*", to_count: "1" }
attributes:
  - { name: payRunId, type: "id", required: true }
  - { name: period, type: "PayPeriod", required: true }
  - { name: calculatedAt, type: "date-time", required: true }
  - { name: releasedBy, type: "payroll clerk, optional", required: true }
  - { name: releasedAt, type: "date-time, optional", required: true }
  - { name: paidAt, type: "date-time, optional", required: true }
  - { name: status, type: "state", required: true }
sources: [FR-050, FR-051, FR-052, NFR-020, NFR-022]
open_questions:
  - "OPEN-023: bank, payment format and cut-off"
life_out: [remove]
---

# PayRun

The pay of every member of staff for one pay period, worked out, checked and released by a payroll clerk, then paid by the bank; never changed once released (RULE-018).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Released or not as a whole: no staff member is paid from half a run. | each payslip its own root: a release would span thousands of saves | payroll packages' pay run; ISO 20022 pain.001 batch (unverified) |
| Aggregate root | PayRun | Its payslips are released together, once. |  |  |

## Built as

Stored in tables `pay_pay_run` and `pay_payslip` of the [payroll data](../../architecture/data/payroll.md); served by the [payroll operations](../../architecture/api/payroll.md), in the payroll hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/pay-run-states.puml) and each use case's own state diagram draw from it, and name the same states.

### States

| State | Means | Ends here? |
|---|---|---|
| `Calculated` | worked out, being checked | no |
| `Discarded` | replaced by a later calculation before release | yes |
| `Released` | released by the clerk; payments sent to the bank, payslips issued | no |
| `Paid` | the bank confirmed the payments | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | start | Payroll clerk | the period has ended; no run of the period is `Released` or `Paid` (RULE-018) | `Calculated` |  | UC-016 step 2 |
| `Calculated` | recalculate | Payroll clerk |  | `Discarded` | a new `Calculated` run replaces it | UC-016 3a |
| `Calculated` | release | Payroll clerk | no duty of the period is flagged and unsettled | `Released` | payments sent; payslips issued; PayRunReleased sent | UC-016 step 5 |
| `Released` | bank confirms | Bank |  | `Paid` |  | UC-016 step 6 |

### Refused moves

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Calculated` | release with flagged duties | refuses: "Settle the flagged duties first: <n> left" | AC-016-03 |
| `Released` | start another run for the period | refuses: "Pay for this period is already released" | AC-016-06 |
| `Released` | change a payslip | refuses: "A released pay run cannot be changed; add an adjustment to the next pay run" | AC-016-09 |
| `Paid` | change a payslip | refuses: "A released pay run cannot be changed; add an adjustment to the next pay run" | AC-016-09 |

Out of its life on purpose (assumed): removing a pay run (`remove`), by RULE-018; retention is OPEN-025.
