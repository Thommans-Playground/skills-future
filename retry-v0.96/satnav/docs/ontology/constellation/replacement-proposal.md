---
name: ReplacementProposal
context: constellation
type: value-object
status: draft
definition: "The system's suggestion, when a satellite fails, of which spare to launch into the vacated slot and by when."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: failed, type: "Satellite id", required: true }
  - { name: spare, type: "Satellite id", required: false }
  - { name: slot, type: "OrbitalSlot id", required: true }
  - { name: deadline, type: "time", required: true }
sources: [FR-021, FR-022]
open_questions: []
---

# ReplacementProposal

The system's suggestion, when a satellite fails, of which spare to launch into the vacated slot and by when.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A suggestion worked out from the current state; it is accepted or not, never edited. |  | VBench only |
