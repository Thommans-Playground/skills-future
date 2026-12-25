---
id: RULE-001
name: Enough balance
context: leave
status: approved
statement: "A request is refused when its days would take the employee's balance of its leave type, for the year of its first day, below the lowest balance the policy allows (zero unless a LeaveRule says otherwise), counting their Pending and Approved requests."
applies_to: [LeaveRequest, LeaveBalance]
satisfies: [FR-002, FR-003]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-005: whether sick leave is checked against a balance at all"
---

# RULE-001: Enough balance

Without it, two requests could spend the same days, and HR would find out only at year end. Pending requests count,
so a second request cannot slip in while the first waits.
