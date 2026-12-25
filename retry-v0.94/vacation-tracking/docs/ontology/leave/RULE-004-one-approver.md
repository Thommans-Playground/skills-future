---
id: RULE-004
name: Only the approver decides
context: leave
status: approved
statement: "Only the request's approver, who is the employee's approving manager when it became Pending, may approve or refuse it, once, and never a request of their own."
applies_to: [LeaveRequest, ManagerDecision, Employee]
satisfies: [FR-004, FR-007, NFR-007]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-001: which manager approves when an employee has several"
  - "OPEN-008: may someone approve for an absent manager"
---

# RULE-004: Only the approver decides

The brief allows at most one manual approval, by the immediate manager (REQ-003).
