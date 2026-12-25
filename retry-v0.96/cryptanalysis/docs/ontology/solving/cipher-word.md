---
name: CipherWord
context: solving
type: value-object
status: draft
definition: "One run of ciphertext letters between word breaks, with its letter pattern: which of its letters repeat, and where."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: is matched against, to: Lexicon, from_count: "0..*", to_count: "1", kind: dependency }
attributes: 
  - { name: letters, type: string, required: true }
  - { name: position, type: integer, required: true }
  - { name: pattern, type: "string, such as ABCA", required: true }
sources: [FR-017, FR-018, FR-022, CTX-007]
open_questions: []
---

# CipherWord

Most English knowledge works word by word: likely short words (FR-017), pattern words such as S?ALL (FR-018) and the
check that a word can still be English (FR-022). CipherWord is part of the small model shared with English knowledge
(see the [context map](../README.md)).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A word is its letters and position; the pattern follows from the letters. | entity: it never changes. | classical cryptanalysis: pattern words |

## Built as

In the [Solving hexagon](../../architecture/hexagons.md#solving), held in memory for one solve; nothing is stored ([overview](../../architecture/overview.md#persistence)).
