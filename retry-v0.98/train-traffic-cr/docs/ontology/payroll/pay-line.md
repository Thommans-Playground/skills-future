---
name: PayLine
context: payroll
type: entity
aggregate: PayRun
status: draft
definition: "One staff member's pay in one pay run: for train crew, their normal and overtime hours and the pay for each."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "pays", to: StaffMember, from_count: "0..*", to_count: "1" }
attributes:
  - { name: staffNumber, type: "id", required: true }
  - { name: normalHours, type: "hours, train crew", required: false }
  - { name: overtimeHours, type: "hours, train crew", required: false }
  - { name: pay, type: "money, gross", required: true }
sources: [FR-024, FR-025]
open_questions: []
---

# PayLine

One staff member's pay in one pay run. Gross pay only, until OPEN-022 says what else payroll covers.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | entity | It has its own identity within the run and is checked line by line. | value-object: a correction would have nothing to name | HR Open Standards pay line, unverified |
| Aggregate root | PayRun | It is saved and released with its run. | | |

## Built as

Stored in table `py_pay_line` of the [payroll data](../../architecture/data/payroll.md).
