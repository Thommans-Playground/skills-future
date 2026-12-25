---
name: LeaveBalance
context: leave
type: aggregate-root
status: approved
definition: "How much of one LeaveType an employee has in one leave year: the policy's entitlement plus HR adjustments and manager awards, less the days of their Pending and Approved requests."
aliases: [balance, quota, allowance]
not_to_be_confused_with:
  - { name: LeaveRequest, because: "a request uses days; the balance says how many are left" }
relations:
  - { verb: belongs to, to: Employee, from_count: "0..*", to_count: "1" }
  - { verb: is of, to: LeaveType, from_count: "0..*", to_count: "1" }
  - { verb: holds, to: BalanceEntry, from_count: "1", to_count: "0..*", kind: composition }
attributes:
  - { name: employee, type: EmployeeId, required: true }
  - { name: leaveType, type: LeaveType, required: true }
  - { name: year, type: integer, required: true }
  - { name: version, type: integer, required: true }
sources: [FR-010, FR-016, FR-019, FR-025]
life_out: [remove]
open_questions:
  - "OPEN-003: which leave data HR keys in and which comes from the legacy systems"
  - "OPEN-010: how long leave records are kept"
---

# LeaveBalance

What an employee has left. Only HR adjustments and manager awards are written here, as BalanceEntry rows; the
entitlement comes from the LeavePolicy and the days used are counted from the employee's requests, so a request
never writes to the balance (see LeaveRequest, Why modelled this way).

A balance is made when the HR feed adds an employee, for each leave type and year. It is never removed, so past years
can still be shown and explained: `life_out: [remove]`. How long it is kept is OPEN-010.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | HR and managers change it on their own, apart from any request | a field on Employee: every balance change would lock the employee | SAP HCM absence quotas; time-off plans in HR suites, unverified |
| Aggregate root | LeaveBalance, per employee, leave type and year | an award and an HR adjustment at the same time must not lose each other | one balance for all years: a carry-over could not be told from a new year's days | common practice |

## Built as

Stored in table `lv_leave_balance` of the [leave data](../../architecture/data/leave.md); served by the [vacation-tracking API](../../architecture/api/vacation-tracking.md).
