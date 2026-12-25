---
name: Payslip
context: payroll
type: entity
aggregate: PayRun
status: draft
definition: "One staff member's pay in one pay run: hours, overtime, gross pay, deductions, adjustments and net pay."
aliases: [pay statement]
not_to_be_confused_with: []
relations:
  - { verb: "pays", to: StaffMember, from_count: "0..*", to_count: "1" }
  - { verb: "counts", to: WorkedHours, from_count: "1", to_count: "0..*", kind: composition }
attributes:
  - { name: staffId, type: "StaffMember id", required: true }
  - { name: normalHours, type: "hours", required: true }
  - { name: overtimeHours, type: "hours", required: true }
  - { name: gross, type: "money", required: true }
  - { name: deductions, type: "list of money", required: true }
  - { name: adjustments, type: "list: amount, the pay run it corrects", required: true }
  - { name: net, type: "money", required: true }
sources: [FR-050, FR-051, FR-052]
open_questions:
  - "OPEN-023: how payslips reach staff"
---

# Payslip

One staff member's pay in one pay run: hours, overtime, gross pay, deductions, adjustments and net pay. Issued when its pay run is released.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | entity | Has its own identity inside the run (one per staff member) and is issued to that person. | value-object: a person asks about their payslip by its identity | payroll packages' payslip (unverified) |
| Aggregate root | PayRun | Released with the run, never alone (RULE-018). |  |  |

## Built as

Stored in table `pay_payslip` of the [payroll data](../../architecture/data/payroll.md), part of its pay run.
