---
name: Ciphertext
context: solving
type: value-object
status: draft
definition: "The enciphered message exactly as handed over: letters A to Z, read without regard to case, and any other characters, which stand as in the plaintext."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: text, type: string, required: true }
sources: [FR-001, FR-005, CTX-004, CTX-007]
open_questions: ["OPEN-004: whether word breaks and punctuation are always kept; and what other characters may appear"]
---

# Ciphertext

The input string. Only its letters are enciphered (CTX-007); word breaks and punctuation are kept and give the word
patterns the heuristics work on.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Two ciphertexts with the same characters are the same; it never changes. | entity: nothing about it changes over time. | classical cryptanalysis: the cryptogram as given |

## Built as

In the [Solving hexagon](../../architecture/hexagons.md#solving), held in memory for one solve; nothing is stored ([overview](../../architecture/overview.md#persistence)).
