---
name: PortalSignOn
context: staff
type: external-system
status: approved
definition: "The intranet portal's single sign-on, which tells the application who is signed in."
aliases: [SSO, portal]
relations:
  - { verb: names, to: Employee, from_count: "1", to_count: "0..*" }
attributes: []
sources: [NFR-006, CTX-007]
open_questions: []
---

# PortalSignOn

Not ours. Its session names a person; the staff context finds the Employee.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Outside the boundary, a constraint of the brief | | |
| Aggregate root | none | | | |
