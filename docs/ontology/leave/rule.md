---
name: Rule
context: leave
type: value-object
status: approved
definition: "One check a request must pass, owned by a leave category or a site, that says why when it fails."
relations:
  []
attributes:
  - { name: kind, type: rule kind, required: true }
  - { name: parameters, type: values, required: true }
  - { name: explanation, type: text, required: true }
sources: [FR-002, FR-016, FR-019]
open_questions:
  - "OPEN-001: which kinds of rule are needed?"
---

# Rule

A rule explains itself, so a refusal can name it (FR-002) and, later, warn before submitting (FR-019).
