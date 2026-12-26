---
name: SafeSeparation
context: collision-avoidance
type: value-object
status: approved
definition: "The least distance two trains must keep, from their speeds, braking and a safety margin."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: distance, type: "yards", required: true }
  - { name: margin, type: "yards", required: true }
sources: [FR-012]
open_questions:
  - "OPEN-015: the safety margin and where braking figures come from"
---

# SafeSeparation

The least distance two trains must keep, from their speeds, braking and a safety margin.

Rules: RULE-010.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Worked out from values each time. | — | ERTMS/ETCS movement authority and braking curves |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).
