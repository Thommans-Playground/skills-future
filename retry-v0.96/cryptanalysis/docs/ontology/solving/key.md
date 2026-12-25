---
name: Key
context: solving
type: value-object
status: draft
definition: "The substitutions in force for a cryptogram: those of its hints, its assumptions in force and its conclusions in force, one to one."
aliases: [partial key]
not_to_be_confused_with: []
relations: 
  - { verb: is made of, to: Substitution, from_count: "1", to_count: "0..26" }
attributes: []
sources: [FR-007, FR-011, FR-013, CTX-003]
open_questions: []
---

# Key

What the solver currently believes the cipher is. It is never edited directly: it follows the hints, assumptions and
conclusions in force, so retracting an assumption takes its letters out of the key (RULE-003).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | It is worked out from the hints, assumptions and conclusions in force, and replaced whenever they change. | entity: a stored key could drift from the assumptions it should follow. | classical cryptanalysis: the (partial) key |

## Built as

In the [Solving hexagon](../../architecture/hexagons.md#solving), held in memory for one solve; nothing is stored ([overview](../../architecture/overview.md#persistence)).
