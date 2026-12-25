---
name: WordHypothesis
context: solving
type: value-object
status: draft
definition: "A guess that one cipher word is a given English word, checked against the evidence in the cryptogram before any assumption is made from it."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: is about, to: CipherWord, from_count: "0..*", to_count: "1" }
attributes: 
  - { name: englishWord, type: string, required: true }
sources: [FR-016, FR-018]
open_questions: ["OPEN-012: whether an adopted word hypothesis is one assumption or one per new letter"]
---

# WordHypothesis

Reasoning from a hypothesis back to its evidence (FR-016): "this word is THE" is checked against every other place
its letters appear before the solver commits to it.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | It is a cipher word and an English word; it changes nothing until adopted. | entity: once adopted, its letters live on as assumptions, which carry the history. | blackboard architecture: a hypothesis at the word level |

## Built as

In the [Solving hexagon](../../architecture/hexagons.md#solving), held in memory for one solve; nothing is stored ([overview](../../architecture/overview.md#persistence)).
