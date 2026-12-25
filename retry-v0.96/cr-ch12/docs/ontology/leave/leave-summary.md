---
name: LeaveSummary
context: leave
type: value-object
status: approved
definition: "What another internal system is given about one employee: their balance of each leave type and their approved leave in the window."
aliases: [summary]
relations:
  - { verb: describes, to: Employee, from_count: "0..*", to_count: "1" }
attributes:
  - { name: employee, type: EmployeeId, required: true }
  - { name: balances, type: "list of (LeaveType, days left)", required: true }
  - { name: approvedLeave, type: "list of (LeavePeriod, shown type)", required: true }
  - { name: asOf, type: timestamp, required: true }
sources: [FR-025, NFR-013]
open_questions:
  - "OPEN-009: which systems may ask, and may it show sick leave"
---

# LeaveSummary

The published language of the summary service. Sick leave shows only as "absent" (NFR-013) until OPEN-009 says
otherwise.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Built on each call from requests and balances; never stored | a stored copy: would go stale | HR Open Standards leave and absence messages, unverified |
| Aggregate root | none: a read model | | | |
