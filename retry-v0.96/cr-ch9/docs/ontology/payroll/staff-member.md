---
name: StaffMember
context: payroll
type: aggregate-root
status: draft
definition: "A person the operator pays, with the pay details payroll needs: whether they are train crew, their pay basis and rate, their bank account and their deductions."
aliases: [employee]
not_to_be_confused_with:
  - { name: CrewDuty, because: "a duty is one spell of work; a staff member is the person" }
relations:
  - { verb: "works", to: CrewDuty, from_count: "1", to_count: "0..*" }
attributes:
  - { name: staffId, type: "id", required: true }
  - { name: name, type: "text", required: true }
  - { name: trainCrew, type: "yes or no", required: true }
  - { name: payBasis, type: "hourly or salaried", required: true }
  - { name: rate, type: "money per hour, or per pay period", required: true }
  - { name: bankAccount, type: "account, encrypted", required: true }
  - { name: deductions, type: "list (OPEN-023)", required: true }
  - { name: status, type: "state", required: true }
sources: [FR-049, FR-050, NFR-021]
open_questions:
  - "OPEN-022: how staff who are not train crew are paid"
  - "OPEN-023: which deductions"
life_out: [remove]
---

# StaffMember

A person the operator pays, with the pay details payroll needs: whether they are train crew, their pay basis and rate, their bank account and their deductions. Pay and bank details are personal data (NFR-021).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Kept and changed by the payroll clerk on its own, read by every pay run by ID. | part of PayRun: a person outlives every run | payroll packages' employee master record (unverified) |
| Aggregate root | StaffMember | Pay details change together, in one save. |  |  |

## Built as

Stored in table `pay_staff_member` of the [payroll data](../../architecture/data/payroll.md); served by the [payroll operations](../../architecture/api/payroll.md), in the payroll hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/staff-member-states.puml) draws from it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Active` | paid in each pay run | no |
| `Left` | no longer paid; kept for the record | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | add pay details | Payroll clerk |  | `Active` | logged | UC-016 1a |
| `Active` | change pay details | Payroll clerk |  | `Active` | logged; applies to runs not yet released | UC-016 1a |
| `Active` | leave | Payroll clerk |  | `Left` | paid up to the day they left | FR-049 |

### Refused moves

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Left` | sign on duty | refuses: "You are not on the payroll; ask the payroll office" | AC-015-08 |

Out of its life on purpose (assumed): removing a staff member (`remove`): pay records are kept as the law says (OPEN-025).
