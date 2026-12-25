---
name: LogEntry
context: audit
type: entity
status: approved
definition: "A record that someone did something to a request, balance, rule or override, and when."
relations:
  - { verb: records, to: LeaveRequest, from_count: "0..*", to_count: "0..1" }
  - { verb: records, to: LeaveBalance, from_count: "0..*", to_count: "0..1" }
attributes:
  - { name: who, type: Employee ID, required: true }
  - { name: what, type: text, required: true }
  - { name: when, type: date and time, required: true }
  - { name: subject, type: ID, required: true }
sources: [FR-010, NFR-005]
---

# LogEntry

Never changed or removed (NFR-005).
