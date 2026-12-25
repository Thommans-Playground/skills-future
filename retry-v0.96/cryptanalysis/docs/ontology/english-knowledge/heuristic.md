---
name: Heuristic
context: english-knowledge
type: aggregate-root
status: draft
life_out: [change, remove]
definition: "One piece of a skilled solver's know-how about English that, given a cryptogram as it stands, suggests assumptions, draws conclusions or finds contradictions."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: makes, to: Suggestion, from_count: "1", to_count: "0..*" }
  - { verb: looks up, to: Lexicon, from_count: "0..*", to_count: "0..1", kind: dependency }
  - { verb: uses, to: LetterStatistics, from_count: "0..*", to_count: "0..1", kind: dependency }
  - { verb: is recorded from, to: HeuristicSource, from_count: "1", to_count: "1..*" }
attributes: 
  - { name: name, type: string, required: true }
  - { name: kind, type: "short-word | word-pattern | letter-frequency | vowel-consonant | letter-pair | affix | spelling | grammar", required: true }
sources: [REQ-004, REQ-005, FR-010, FR-017, FR-018, FR-019, FR-020, FR-021, FR-022, FR-023, FR-024, NFR-004]
open_questions: ["OPEN-005: who the expert solvers are; and how their heuristics are recorded"]
---

# Heuristic

Kinds named in the brief: likely short words, word patterns, letter frequency, vowels and consonants, letter pairs and
doubles, prefixes and suffixes, spelling and word structure, grammar (REQ-004). A heuristic never changes a cryptogram
itself (RULE-010).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Each heuristic is added, changed or removed on its own by the knowledge engineer (NFR-004) and carries its own source. | entity under a knowledge base root: nothing must stay consistent across heuristics in one change. | blackboard architecture: a knowledge source; rule-based expert systems: a rule |

## Built as

In the [English knowledge hexagon](../../architecture/hexagons.md#english-knowledge); heuristics are code in its catalogue, the words come from the word list through `english_knowledge.WordSource`.

## Life outside the running solver

A heuristic is changed or removed in the solver's code under the project's review (UC-002 1a, 1b), not by an
operation of the running solver, so no system operation changes or removes one: `life_out: [change, remove]`.
