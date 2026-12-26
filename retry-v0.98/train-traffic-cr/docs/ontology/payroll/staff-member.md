---
name: StaffMember
context: payroll
type: aggregate-root
status: draft
definition: "A person the operator pays, known by their staff number: either train crew, paid by the hour, or other staff."
aliases: [employee]
not_to_be_confused_with:
  - { name: Driver, because: "a driver is a role on a train's onboard computer in access.md; a staff member is a person on the payroll, who may be a driver" }
relations: []
attributes:
  - { name: staffNumber, type: "id", required: true }
  - { name: kind, type: "train crew | other", required: true }
  - { name: normalHourlyRate, type: "money per hour, for train crew", required: false }
  - { name: payTerms, type: "unknown, for other staff (OPEN-023)", required: false }
sources: [FR-023, FR-024, FR-025]
open_questions: ["OPEN-023: how staff who are not train crew are paid", "OPEN-024: where staff records and rates come from and who keeps them"]
life_out: [make, change, remove]
---

# StaffMember

A person the operator pays, known by their staff number: either train crew, paid by the hour, or other staff.

**Out of its life here:** make, change, remove, because staff records and rates are taken over from the old payroll
machine and no requirement yet says who keeps them (OPEN-024).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Each person's terms stand on their own and are read by every pay run. | entity under PayRun: the person would be copied into every run | HR Open Standards (person, employment), unverified |
| Aggregate root | StaffMember | It is its own root: what must stay consistent is inside it. | | |

## Built as

Stored in table `py_staff_member` of the [payroll data](../../architecture/data/payroll.md); served by the [payroll-service API](../../architecture/api/payroll-service.md).
