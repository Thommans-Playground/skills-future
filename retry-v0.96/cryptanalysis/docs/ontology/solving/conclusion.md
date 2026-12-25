---
name: Conclusion
context: solving
type: entity
aggregate: Cryptogram
status: draft
definition: "A substitution worked out as a consequence of the hints and assumptions in force, resting on the assumptions it was drawn from."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: carries, to: Substitution, from_count: "1", to_count: "1" }
  - { verb: rests on, to: Assumption, from_count: "0..*", to_count: "1..*" }
  - { verb: is drawn by, to: Heuristic, from_count: "0..*", to_count: "1" }
attributes: 
  - { name: drawnBy, type: "Heuristic name", required: true }
  - { name: state, type: "InForce | Retracted", required: true }
sources: [FR-011, FR-012, FR-013]
open_questions: []
---

# Conclusion

Following an assumption's consequences (FR-011) produces conclusions: for example, once a three-letter word's first two
letters are T and H, a heuristic concludes the third is E. Each one names what it rests on (FR-012), so retracting an
assumption takes its conclusions with it.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | entity | It has its own life: drawn, then perhaps retracted when its basis falls. | value-object: it would lose the link to the assumptions it rests on. | truth maintenance systems: a derived node with its justification |
| Aggregate root | Cryptogram | It must leave the key in the same change as the assumption it rests on (RULE-003). | | |

## Built as

In the [Solving hexagon](../../architecture/hexagons.md#solving), held in memory for one solve; nothing is stored ([overview](../../architecture/overview.md#persistence)).

## Lifecycle

The table is the record. The [state diagram](diagrams/conclusion-states.puml) draws from it.

### States

| State | Means | Ends here? |
|---|---|---|
| `InForce` | believed because what it rests on is believed; its substitution is in the key | no |
| `Retracted` | an assumption it rests on was retracted | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | draw | Reasoner, on a heuristic's finding | keeps RULE-001 | `InForce` | | UC-001 step 4 |
| `InForce` | retract: basis gone | Reasoner | an assumption it rests on was retracted | `Retracted` | | UC-001 5a, 3b |
