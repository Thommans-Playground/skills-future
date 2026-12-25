---
name: Suggestion
context: english-knowledge
type: value-object
status: draft
definition: "What one heuristic proposes about a cryptogram as it stands: a substitution or a word hypothesis, with how promising it is and what it rests on."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: proposes, to: Substitution, from_count: "0..*", to_count: "0..1" }
  - { verb: proposes, to: WordHypothesis, from_count: "0..*", to_count: "0..1" }
attributes: 
  - { name: strength, type: "number, higher is more promising", required: true }
  - { name: heuristic, type: "Heuristic name", required: true }
  - { name: restsOn, type: "assumptions and conclusions it used", required: true }
sources: [FR-010, FR-015, FR-016]
open_questions: []
---

# Suggestion

What crosses from English knowledge to solving (see the [context map](../README.md)). The Reasoner turns the most
promising one into an Assumption (FR-010) and keeps its heuristic's name (FR-015).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A proposal at one moment; it is used or dropped. | entity: nothing tracks it once the Reasoner has chosen. | blackboard architecture: a knowledge source's proposed change |

## Built as

In the [English knowledge hexagon](../../architecture/hexagons.md#english-knowledge); heuristics are code in its catalogue, the words come from the word list through `english_knowledge.WordSource`.
