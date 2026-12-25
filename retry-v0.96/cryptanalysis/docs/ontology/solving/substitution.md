---
name: Substitution
context: solving
type: value-object
status: draft
definition: "A pairing of one ciphertext letter with the one plaintext letter it stands for."
aliases: []
not_to_be_confused_with: [{ name: Assumption, because: "a substitution is only a pairing; an assumption is a substitution the solver has chosen to believe, with what it rests on" }]
relations: []
attributes: 
  - { name: cipherLetter, type: "letter A-Z", required: true }
  - { name: plainLetter, type: "letter A-Z", required: true }
sources: [FR-006, FR-010, CTX-003]
open_questions: []
---

# Substitution

The smallest fact the solver deals in. A Hint, an Assumption and a Conclusion each carry one; the Key is the set in
force. Part of the model shared with English knowledge.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A pairing is its two letters and nothing more. | entity: whether it is a hint, an assumption or a conclusion is said by those concepts, not by the pairing. | classical cryptanalysis: an entry in the key |

## Built as

In the [Solving hexagon](../../architecture/hexagons.md#solving), held in memory for one solve; nothing is stored ([overview](../../architecture/overview.md#persistence)).
