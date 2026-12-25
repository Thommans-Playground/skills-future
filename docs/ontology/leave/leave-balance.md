---
name: LeaveBalance
context: leave
type: aggregate-root
status: approved
definition: "How much leave of one category an employee has for one year: their allowance, awards, and what is taken or booked."
relations:
  - { verb: belongs to, to: Employee, from_count: "0..*", to_count: "1" }
  - { verb: is for, to: LeaveCategory, from_count: "0..*", to_count: "1" }
  - { verb: includes, to: Award, from_count: "1", to_count: "0..*", kind: composition }
attributes:
  - { name: employee, type: Employee ID, required: true }
  - { name: category, type: LeaveCategory ID, required: true }
  - { name: year, type: year, required: true }
  - { name: allowance, type: hours, required: true }
  - { name: booked, type: hours, required: true }
sources: [FR-003, FR-006, FR-012, FR-015]
open_questions:
  - "OPEN-004: does HR's legacy system or this one own balances?"
---

# LeaveBalance

HR sets the allowance (FR-015); approving reduces it, cancelling restores it.
