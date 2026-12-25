---
name: Reasoner
context: solving
type: domain-service
status: draft
definition: "The solver's control: it asks the heuristics for suggestions, makes the most promising assumption, works out its consequences, retracts on a contradiction or when stuck, and decides when the cryptogram is solved or unsolvable."
aliases: []
not_to_be_confused_with: [{ name: Heuristic, because: "a heuristic only suggests or judges; the Reasoner alone decides what is believed" }]
relations: 
  - { verb: works on, to: Cryptogram, from_count: "1", to_count: "1", kind: dependency }
  - { verb: asks, to: Heuristic, from_count: "1", to_count: "1..*", kind: dependency }
attributes: []
sources: [FR-003, FR-010, FR-011, FR-013, FR-014, FR-016, NFR-001, NFR-002]
open_questions: []
---

# Reasoner

One place decides what to believe next, so every assumption is recorded the same way (RULE-010) and every solve ends
(RULE-006, NFR-002).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-service | It holds no state of its own; it acts on a Cryptogram using Heuristics. | putting this on Cryptogram: the cryptogram would need to know every heuristic. | blackboard architecture: the control component that picks which knowledge source acts next |

## Built as

In the [Solving hexagon](../../architecture/hexagons.md#solving), held in memory for one solve; nothing is stored ([overview](../../architecture/overview.md#persistence)).
