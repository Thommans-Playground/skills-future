---
name: LeaveRequestStatusChanged
context: leave
type: domain-event
status: approved
definition: "A LeaveRequest moved to a new status; published as leave-request.status-changed."
aliases: []
relations:
  - { verb: reports on, to: LeaveRequest, from_count: "0..*", to_count: "1" }
attributes:
  - { name: requestId, type: RequestId, required: true }
  - { name: employee, type: EmployeeId, required: true }
  - { name: from, type: "status, or none for a new request", required: true }
  - { name: to, type: status, required: true }
  - { name: approver, type: EmployeeId, required: false }
  - { name: at, type: timestamp, required: true }
sources: [FR-013, FR-014]
open_questions: []
---

# LeaveRequestStatusChanged

Every move in the LeaveRequest lifecycle publishes this. The e-mail sender reacts to it, so no use case sends e-mail
itself.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Something that happened that others react to | one event per move: the only consumer treats them all the same way | common practice |
| Aggregate root | LeaveRequest publishes it | | | |
