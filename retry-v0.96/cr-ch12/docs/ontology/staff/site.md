---
name: Site
context: staff
type: value-object
status: approved
definition: "A company location, by its HR code and name; it decides which site LeavePolicy applies to an employee."
aliases: [location, office]
relations: []
attributes:
  - { name: code, type: text, required: true }
  - { name: name, type: text, required: true }
sources: [FR-002, FR-023, CTX-002]
open_questions: []
---

# Site

The brief's "local site". Its code comes from HR's records.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A code and a name from HR; nothing about a site changes here | an aggregate root: no use case makes, changes or removes a site | HR Open Standards organisation and location codes, unverified |
| Aggregate root | none: held by Employee and LeavePolicy | | | |
