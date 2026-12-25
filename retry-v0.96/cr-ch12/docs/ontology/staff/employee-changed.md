---
name: EmployeeChanged
context: staff
type: domain-event
status: approved
definition: "An employee joined or left, or their site or approving manager changed, in HR's records; published as employee.changed."
aliases: []
relations:
  - { verb: reports on, to: Employee, from_count: "0..*", to_count: "1" }
attributes:
  - { name: employee, type: EmployeeId, required: true }
  - { name: changed, type: "joined | site | approving manager | left", required: true }
  - { name: before, type: text, required: true }
  - { name: after, type: text, required: true }
  - { name: at, type: timestamp, required: true }
sources: [FR-023]
open_questions: []
---

# EmployeeChanged

The leave context listens: for a joiner it makes their LeaveBalance rows; for a new approving manager it moves their Pending requests.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Staff does not need to know who reacts | a direct call into leave: staff would depend on leave | common practice |
| Aggregate root | Employee publishes it | | | |
