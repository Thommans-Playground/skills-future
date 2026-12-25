---
name: Hint
context: solving
type: value-object
status: draft
definition: "A substitution the person gives with the cryptogram, taken as fact: applied before any assumption and never retracted."
aliases: []
not_to_be_confused_with: [{ name: Assumption, because: "an assumption is the solver's own guess and can be retracted; a hint is given and never is" }]
relations: 
  - { verb: carries, to: Substitution, from_count: "1", to_count: "1" }
attributes: []
sources: [REQ-002, FR-006, FR-007, FR-008, FR-009]
open_questions: ["OPEN-007: what happens when hints clash; assumed: they are refused and named"]
---

# Hint

Hints start the solve from what the person knows (REQ-002). Because they are facts, backtracking never touches them
(RULE-002); a wrong hint can only end in a no-progress report.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A hint is its two letters; it does not change once given. | entity: a hint has no history. | classical cryptanalysis: a crib or a given letter |
| Aggregate root | Cryptogram | Hints must keep the one-to-one rule with the rest of the key (RULE-001). | | |

## Built as

In the [Solving hexagon](../../architecture/hexagons.md#solving), held in memory for one solve; nothing is stored ([overview](../../architecture/overview.md#persistence)).
