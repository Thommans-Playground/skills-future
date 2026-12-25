---
name: Assumption
context: solving
type: entity
aggregate: Cryptogram
status: draft
definition: "A substitution the solver chooses to believe without proof, on a suggestion from one heuristic, resting on the assumptions and conclusions that suggestion used."
aliases: []
not_to_be_confused_with: [{ name: Conclusion, because: "a conclusion is worked out from assumptions and is not chosen; it falls when what it rests on falls" }, { name: Hint, because: "a hint is given and never retracted" }]
relations: 
  - { verb: carries, to: Substitution, from_count: "1", to_count: "1" }
  - { verb: rests on, to: Assumption, from_count: "0..*", to_count: "0..*" }
  - { verb: rests on, to: Conclusion, from_count: "0..*", to_count: "0..*" }
  - { verb: is suggested by, to: Heuristic, from_count: "0..*", to_count: "1" }
  - { verb: comes from, to: WordHypothesis, from_count: "0..*", to_count: "0..1" }
attributes: 
  - { name: order, type: "integer, counting up within the solve", required: true }
  - { name: suggestedBy, type: "Heuristic name", required: true }
  - { name: state, type: "InForce | Retracted", required: true }
  - { name: retractedBecause, type: text, required: false }
sources: [REQ-003, FR-010, FR-012, FR-013, FR-014, FR-015, NFR-001]
open_questions: ["OPEN-012: whether a word hypothesis becomes one assumption or one per letter; assumed: one per new letter; each coming from the hypothesis", "OPEN-014: which assumption is at fault in a contradiction; assumed: the latest one it rests on"]
---

# Assumption

The heart of trial and error (REQ-003). Each one records what suggested it (FR-015) and what it rests on (FR-012), so a
wrong one can be retracted with everything built on it, and nothing else.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | entity | Each assumption has its own place in the order made and its own life: in force, then perhaps retracted. Two assumptions of the same pairing made at different times are different. | value-object: it would lose its order and its retraction, which backtracking needs. | truth maintenance systems: an assumption node with its justifications |
| Aggregate root | Cryptogram | Retracting one must take out everything resting on it and keep the key one to one, in one change (RULE-001, RULE-003). | | |

## Built as

In the [Solving hexagon](../../architecture/hexagons.md#solving), held in memory for one solve; nothing is stored ([overview](../../architecture/overview.md#persistence)).

## Lifecycle

The table is the record. The [state diagram](diagrams/assumption-states.puml) draws from it.

### States

| State | Means | Ends here? |
|---|---|---|
| `InForce` | believed; its substitution is in the key | no |
| `Retracted` | no longer believed; its substitution has left the key; it stays in the record with why | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | make | Reasoner | the cryptogram is `Solving`; the substitution keeps RULE-001; it is not one retracted on the same basis (RULE-006) | `InForce` | its consequences worked out | UC-001 step 3 |
| `InForce` | retract: at fault | Reasoner | a contradiction rests on it and it is the latest such assumption | `Retracted` | everything resting on it retracted (RULE-003) | UC-001 5a |
| `InForce` | retract: stuck | Reasoner | no promising suggestion is left and it is the latest assumption in force | `Retracted` | everything resting on it retracted | UC-001 3b |
| `InForce` | retract: basis gone | Reasoner | an assumption or conclusion it rests on was retracted | `Retracted` | | UC-001 5a, 3b |

### Refused moves

None a person can try. Inside the Reasoner, making a retracted assumption again on the same basis is ruled out by
RULE-006 and proved by AC-001-27.
