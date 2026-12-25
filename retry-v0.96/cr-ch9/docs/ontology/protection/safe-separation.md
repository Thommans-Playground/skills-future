---
name: SafeSeparation
context: protection
type: value-object
status: approved
definition: "The least distance two trains must keep: the following train's braking distance at its speed plus a safety margin."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: brakingDistance, type: "yards", required: true }
  - { name: margin, type: "yards", required: true }
  - { name: lookAhead, type: "seconds", required: true }
sources: [FR-024, FR-026, NFR-005]
open_questions: 
  - "OPEN-001: the margin and look-ahead the standard sets"
---

# SafeSeparation

The least distance two trains must keep: the following train's braking distance at its speed plus a safety margin.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Computed from speed and braking curve each cycle. |  | ETCS braking curves (unverified) |
