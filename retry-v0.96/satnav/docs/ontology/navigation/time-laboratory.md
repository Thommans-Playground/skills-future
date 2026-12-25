---
name: TimeLaboratory
context: navigation
type: external-system
status: draft
definition: "The laboratory whose UTC realisation the system time is steered to."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "provides the reference for", to: SystemTime, from_count: "1", to_count: "0..*" }
attributes: []
sources: [FR-006]
open_questions: []
---

# TimeLaboratory

The laboratory whose UTC realisation the system time is steered to.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Outside the system (CTX-017, assumed). |  |  |
