---
name: HrLegacySystem
context: staff
type: external-system
status: approved
definition: "HR's existing systems, which hold employee information and its changes and give them to this application."
aliases: [HR system, legacy HR]
relations:
  - { verb: describes, to: Employee, from_count: "1", to_count: "0..*" }
attributes: []
sources: [FR-023, FR-024, NFR-004, CTX-009]
open_questions:
  - "OPEN-003: which leave data HR keys in and which comes from the legacy systems"
---

# HrLegacySystem

Not ours; its model is translated at the edge (an anti-corruption layer), so its field names never reach the core.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Outside the boundary | | |
| Aggregate root | none | | | |
