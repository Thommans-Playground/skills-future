---
name: Employee
context: people
type: aggregate-root
status: approved
definition: "A person who works for the company, as HR's systems describe them: their site, their immediate manager, and whether they need approval."
relations:
  - { verb: works at, to: Site, from_count: "0..*", to_count: "1" }
  - { verb: reports to, to: Employee, from_count: "0..*", to_count: "0..1" }
attributes:
  - { name: hrId, type: HR ID, required: true }
  - { name: name, type: text, required: true }
  - { name: email, type: e-mail, required: true }
  - { name: needsApproval, type: boolean, required: true }
  - { name: awardLimit, type: hours, required: false }
sources: [FR-004, FR-012, FR-014]
open_questions:
  - "OPEN-002: who decides which senior staff need no approval?"
---

# Employee

A copy of HR's record, translated at the edge; this system changes only needsApproval and awardLimit.
