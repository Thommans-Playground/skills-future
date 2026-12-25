---
id: RULE-008
name: Every change logged, never altered
context: audit
status: approved
statement: "Every change to a LeaveRequest, LeaveBalance, LeaveRule, an Employee's approval mark or roles adds one ActivityLogEntry in the same save, and no entry is ever changed or removed."
applies_to: [ActivityLogEntry]
satisfies: [FR-021, NFR-008]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-010: how long the activity log is kept"
---

# RULE-008: Every change logged, never altered

The brief asks for a log of every transaction (REQ-009). Written in the same save, so no change can happen without
its entry.

Writing an entry of another aggregate in the same save is the one deliberate exception to one aggregate per
transaction: an entry is only ever added, so it cannot clash with another save.
