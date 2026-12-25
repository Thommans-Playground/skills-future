---
name: LetterStatistics
context: english-knowledge
type: value-object
status: draft
definition: "How often each letter and each pair of letters occurs in English, doubled letters included, and which letters are vowels."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: letterFrequency, type: "letter to share", required: true }
  - { name: pairFrequency, type: "pair to share", required: true }
  - { name: vowels, type: "set of letters", required: true }
sources: [FR-019, FR-020]
open_questions: []
---

# LetterStatistics

Used to rank suggestions (FR-019) and to judge letter pairs such as QU against ZG, LL against QQ (FR-020).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Fixed figures, read only. | entity: they never change during a solve. | common practice: frequency tables |

## Built as

In the [English knowledge hexagon](../../architecture/hexagons.md#english-knowledge); heuristics are code in its catalogue, the words come from the word list through `english_knowledge.WordSource`.
