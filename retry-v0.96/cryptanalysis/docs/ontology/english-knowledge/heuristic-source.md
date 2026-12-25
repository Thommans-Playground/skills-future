---
name: HeuristicSource
context: english-knowledge
type: value-object
status: draft
definition: "Where a heuristic came from: a recorded session with an expert solver, named by role and date, or the brief."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: kind, type: "expert session | brief", required: true }
  - { name: reference, type: "session date and expert's role, or the brief's section", required: true }
sources: [REQ-005, FR-024, CTX-009]
open_questions: ["OPEN-005: who the expert solvers are"]
---

# HeuristicSource

Lets anyone see whose know-how a heuristic is (FR-024, REQ-005). An expert is named by role, not by name, unless they
agree.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A reference, fixed once written. | entity: nothing about it changes. | rule-based expert systems: knowledge acquisition records |

## Built as

In the [English knowledge hexagon](../../architecture/hexagons.md#english-knowledge); heuristics are code in its catalogue, the words come from the word list through `english_knowledge.WordSource`.
