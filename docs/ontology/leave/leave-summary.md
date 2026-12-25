---
name: LeaveSummary
context: leave
type: value-object
status: approved
definition: "What another internal system may know of one employee's leave: their balance in each category and their approved leave ahead, never the category of sick leave."
relations:
  - { verb: is read from, to: LeaveBalance, from_count: "1", to_count: "1..*" }
  - { verb: is read from, to: LeaveRequest, from_count: "1", to_count: "0..*" }
attributes:
  - { name: employee, type: Employee ID, required: true }
  - { name: balances, type: hours by category, required: true }
  - { name: awayDays, type: dates, required: true }
sources: [FR-013, FR-006]
---

# LeaveSummary

A view, made when asked, not stored. Shown through the summary service (FR-013); RULE-005 holds here too.
