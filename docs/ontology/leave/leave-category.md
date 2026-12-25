---
name: LeaveCategory
context: leave
type: aggregate-root
status: approved
definition: "A kind of leave, such as vacation, sick leave or personal time, with the rules that check requests for it."
relations:
  - { verb: has, to: Rule, from_count: "1", to_count: "0..*", kind: composition }
attributes:
  - { name: name, type: text, required: true }
  - { name: needsApproval, type: boolean, required: true }
  - { name: hiddenFromManager, type: boolean, required: true }
sources: [FR-001, FR-002, FR-016]
open_questions:
  - "OPEN-001: who writes the rules?"
---

# LeaveCategory

HR manages the categories (FR-016). Sick leave's category is hidden from the manager (RULE-005).
