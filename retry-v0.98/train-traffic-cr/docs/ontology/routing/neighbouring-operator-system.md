---
name: NeighbouringOperatorSystem
context: routing
type: external-system
status: approved
definition: "A neighbouring operator's traffic management system, which hands trains over at the boundary."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "hands over", to: Train, from_count: "0..*", to_count: "0..*" }
attributes: []
sources: [FR-003]
open_questions:
  - "OPEN-005: which neighbours, over which interface"
---

# NeighbouringOperatorSystem

A neighbouring operator's traffic management system, which hands trains over at the boundary.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Not ours (CTX-010). | — | TAF/TAP TSI train running information |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).
