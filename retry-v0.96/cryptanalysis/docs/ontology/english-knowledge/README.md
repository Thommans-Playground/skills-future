---
context: english-knowledge
kind: supporting
status: draft
---

# English knowledge

Holds what a skilled solver knows about English, as separate heuristics with their sources, the Lexicon of known words
and letter statistics. Given a cryptogram as it stands, each heuristic suggests assumptions, draws conclusions or
reports contradictions.

**Not responsible for:** deciding what is believed. Only the Reasoner in [Solving](../solving/README.md) makes or
retracts an assumption (RULE-010).

## Why this boundary

Heuristics change for a different reason and by a different person (the knowledge engineer, from expert sessions,
REQ-005) than the solving core, and must be added one at a time (NFR-004). The blackboard architecture draws the same
line: knowledge sources apart from the blackboard and its control; rule-based expert systems keep the knowledge base
apart from the inference engine.

## What it owns

| Concept | DDD type |
|---|---|
| [Heuristic](heuristic.md) | aggregate-root |
| [Lexicon](lexicon.md) | aggregate-root |
| [LetterStatistics](letter-statistics.md) | value-object |
| [Suggestion](suggestion.md) | value-object |
| [HeuristicSource](heuristic-source.md) | value-object |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `english_knowledge.public.consider(view)` | call: suggestions, conclusions and contradictions for a cryptogram as it stands | Solving's Reasoner |
| `english_knowledge.public.is_word(word)` | query against the Lexicon | Solving, for the solved test (RULE-005) |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| Solving | the shared kernel: Substitution and CipherWord, and the read-only view of a cryptogram | shared kernel | both speak of letters, pairings and cipher words the same way |

## Model

```mermaid
classDiagram
  direction LR
  class Heuristic {
    <<aggregate-root>>
  }
  class Lexicon {
    <<aggregate-root>>
  }
  Heuristic "1" --> "0..*" Suggestion : makes
  Heuristic ..> Lexicon : looks up
  Heuristic ..> LetterStatistics : uses
  Heuristic "1" --> "1..*" HeuristicSource : is recorded from
```

## Built as

Module `english_knowledge` of the cryptogram solver program: [hexagon](../../architecture/hexagons.md#english-knowledge), [operations and errors](../../architecture/api/cryptogram-solver.md). No data page: nothing is stored.

## Use cases here

- UC-002 Record an expert's heuristic: English knowledge owns its rules (RULE-008, RULE-011).
- UC-001 Solve a cryptogram: orchestrated by Solving; English knowledge answers.
