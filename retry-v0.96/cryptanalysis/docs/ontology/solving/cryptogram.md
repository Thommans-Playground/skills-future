---
name: Cryptogram
context: solving
type: aggregate-root
status: draft
definition: "One message enciphered with a single simple substitution cipher, handed over with any hints, together with the state of its solving."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: has, to: Ciphertext, from_count: "1", to_count: "1", kind: composition }
  - { verb: is given with, to: Hint, from_count: "1", to_count: "0..*", kind: composition }
  - { verb: holds, to: Assumption, from_count: "1", to_count: "0..*", kind: composition }
  - { verb: holds, to: Conclusion, from_count: "1", to_count: "0..*", kind: composition }
  - { verb: has in force, to: Key, from_count: "1", to_count: "1", kind: composition }
  - { verb: is split into, to: CipherWord, from_count: "1", to_count: "0..*", kind: composition }
  - { verb: yields, to: Plaintext, from_count: "1", to_count: "0..1" }
attributes: 
  - { name: state, type: "Given | Refused | Solving | Solved | Unsolvable", required: true }
  - { name: refusalReason, type: text, required: false }
sources: [REQ-001, FR-001, FR-002, FR-003, FR-004, FR-005, FR-007, FR-008, CTX-003]
open_questions: ["OPEN-001: how long a cryptogram may be", "OPEN-002: what is reported when stuck beyond saying so"]
---

# Cryptogram

The thing the person hands over and gets back solved. Everything the solver believes about it, hints, assumptions and the
conclusions drawn from them, lives inside it, so the one-to-one rule and retraction can be checked in one place.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | It has an identity for the length of one solve and a state that changes (given, solving, solved, unsolvable, refused). | value-object: the ciphertext alone is a value, but the solving state around it is not. | blackboard architecture: the blackboard holds the problem and every partial solution (docs/references/domains.md) |
| Aggregate root | Cryptogram | The key, the hints, the assumptions and the conclusions must agree with one another at every step (RULE-001, RULE-003), so they change together in one place. | Assumption as its own root: then the one-to-one rule would span two roots and could break between saves. | truth maintenance systems: one network holds every belief and its justification |

## Built as

In the [Solving hexagon](../../architecture/hexagons.md#solving), held in memory for one solve; nothing is stored ([overview](../../architecture/overview.md#persistence)).

## Lifecycle

The table is the record. The [state diagram](diagrams/cryptogram-states.puml) draws from it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Given` | handed over with its hints; nothing checked yet | no |
| `Refused` | it holds no letter, or its hints clash; nothing was solved | yes |
| `Solving` | hints applied; the solver is making and retracting assumptions | no |
| `Solved` | every ciphertext letter has a plaintext letter and every word is in the Lexicon (RULE-005) | yes |
| `Unsolvable` | no promising assumption is left and none is in force to retract: no further progress can be made | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | hand over | person with a cryptogram | none | `Given` | | UC-001 step 1 |
| `Given` | refuse: no letter | solver | the ciphertext holds no letter | `Refused` | reason given | UC-001 2a |
| `Given` | refuse: hints clash | solver | two hints break RULE-001 | `Refused` | the clashing hints named | UC-001 2b |
| `Given` | start | solver | at least one letter; hints keep RULE-001 | `Solving` | every hint applied to the key | UC-001 step 2 |
| `Solving` | solve | solver | RULE-005 holds | `Solved` | plaintext made (RULE-009) | UC-001 step 6 |
| `Solving` | give up | solver | no promising assumption left and no assumption in force, or a contradiction rests on hints alone, or the assumption limit is reached | `Unsolvable` | no-progress report | UC-001 3c, 3d, 5b |

### Refused moves

Once a cryptogram is `Solved`, `Unsolvable` or `Refused`, the Reasoner makes and retracts nothing more; a person
cannot try that, since nothing is kept after the reply.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Refused` | start | refuses: the person hands the cryptogram over again, corrected | AC-001-05, AC-001-07 |
