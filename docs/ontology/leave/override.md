---
name: Override
context: leave
type: entity
status: approved
definition: "An HR clerk's decision to set aside a rule that refused a request, with the reason."
relations:
  []
attributes:
  - { name: by, type: Employee ID, required: true }
  - { name: rule, type: text, required: true }
  - { name: reason, type: text, required: true }
sources: [FR-011]
open_questions:
  - "OPEN-005: may system administrators override too?"
---

# Override

Guarded by RULE-006.
