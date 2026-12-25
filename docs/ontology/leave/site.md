---
name: Site
context: leave
type: aggregate-root
status: approved
definition: "A place employees work from, with its own leave rules, such as its public holidays."
relations:
  - { verb: has, to: Rule, from_count: "1", to_count: "0..*", kind: composition }
attributes:
  - { name: name, type: text, required: true }
sources: [FR-002, FR-016]
---

# Site

Local policy lives here, so an employee need not know it (REQ-001).
