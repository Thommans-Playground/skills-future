---
name: Plaintext
context: solving
type: value-object
status: draft
definition: "The message read back: the ciphertext with every letter replaced by its plaintext letter under the key, and every other character unchanged."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: text, type: string, required: true }
sources: [FR-002, CTX-004]
open_questions: []
---

# Plaintext

What the person gets back when the cryptogram is solved (FR-002). It is made only once RULE-005 holds.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | It is computed from the ciphertext and the key and has no identity. | entity: it has no history of its own. | classical cryptanalysis |

## Built as

In the [Solving hexagon](../../architecture/hexagons.md#solving), held in memory for one solve; nothing is stored ([overview](../../architecture/overview.md#persistence)).
