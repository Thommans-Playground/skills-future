---
name: Lexicon
context: english-knowledge
type: aggregate-root
status: draft
life_out: [change, remove]
definition: "The English words the solver knows, with how common each is, found by length and by letter pattern."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: words, type: "word with its frequency", required: true }
sources: [FR-004, FR-017, FR-018, FR-022]
open_questions: ["OPEN-013: which word list; how many words; and whether names and other proper nouns are in it"]
---

# Lexicon

"An English word it knows" in FR-004 and FR-022 means a word in the Lexicon. Pattern lookup (S?ALL, ABCA) serves
FR-018.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | It is one body of words, replaced or extended as a whole. | value-object inside each heuristic: several heuristics and the solved test (RULE-005) must use the same words. | common practice: a word list with frequencies |

## Built as

In the [English knowledge hexagon](../../architecture/hexagons.md#english-knowledge); heuristics are code in its catalogue, the words come from the word list through `english_knowledge.WordSource`.

## Life outside the running solver

The Lexicon is loaded whole from the word list at start. It is changed or removed only by shipping another word list
(OPEN-013), never while the solver runs: `life_out: [change, remove]`.
