---
name: Contradiction
context: solving
type: value-object
status: draft
definition: "A finding that the hints, assumptions and conclusions in force cannot all hold, naming what it rests on."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: rests on, to: Assumption, from_count: "0..*", to_count: "0..*" }
attributes: 
  - { name: kind, type: "two plain letters | two cipher letters | impossible word", required: true }
  - { name: foundBy, type: "Heuristic name or RULE-001", required: true }
sources: [FR-013, FR-022, CTX-003]
open_questions: ["OPEN-014: which assumption is at fault; assumed: the latest one it rests on"]
---

# Contradiction

Three kinds are known: one ciphertext letter with two plaintext letters, two ciphertext letters with one plaintext letter
(RULE-001), and a word that can be no English word (RULE-007). The solver retracts the latest assumption it rests on
(FR-013, RULE-003).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | It is a finding at one moment, used once to choose what to retract. | domain-event: nothing outside the cryptogram listens for it. | truth maintenance systems: a nogood |

## Built as

In the [Solving hexagon](../../architecture/hexagons.md#solving), held in memory for one solve; nothing is stored ([overview](../../architecture/overview.md#persistence)).
