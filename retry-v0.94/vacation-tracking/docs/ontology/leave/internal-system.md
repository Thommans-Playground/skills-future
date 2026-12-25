---
name: InternalSystem
context: leave
type: external-system
status: approved
definition: "Another company system, registered by a system administrator, that may ask for a LeaveSummary."
aliases: [consumer, client system]
relations:
  - { verb: asks for, to: LeaveSummary, from_count: "0..*", to_count: "0..*" }
attributes:
  - { name: clientId, type: text, required: true }
sources: [FR-025, CTX-011]
open_questions:
  - "OPEN-009: which systems may ask"
---

# InternalSystem

A caller we do not own. Only registered ones are answered.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Outside our boundary | | |
| Aggregate root | none | | | |
