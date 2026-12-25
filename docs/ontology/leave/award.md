---
name: Award
context: leave
type: entity
status: approved
definition: "Personal time a manager gives a direct report, within the limit HR set for that manager."
relations:
  []
attributes:
  - { name: by, type: Employee ID, required: true }
  - { name: hours, type: hours, required: true }
  - { name: reason, type: text, required: false }
sources: [FR-012]
---

# Award

Guarded by RULE-004.
