---
context: solving
kind: core
status: draft
---

# Solving

Takes one cryptogram with its hints and works it out: it holds the key, the hints, the assumptions and the conclusions
drawn from them, retracts what a contradiction or a dead end shows wrong, and decides when the cryptogram is solved or
can make no further progress.

**Not responsible for:** knowing English. Which assumption is promising, and whether a word can be English, comes from
[English knowledge](../english-knowledge/README.md).

## Why this boundary

The key, hints, assumptions and conclusions must agree at every step (RULE-001, RULE-003), so they change together.
The words are the solver's own: cryptogram, ciphertext, plaintext, hint, assumption, contradiction. The line follows
the blackboard architecture, where the blackboard (the problem and its partial solutions) and its control are kept
apart from the knowledge sources, and truth maintenance systems, where beliefs and their justifications live in one
network (see [domain references](../../references/domains.md)).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [Cryptogram](cryptogram.md) | aggregate-root | Given → Solving → Solved or Unsolvable; or Given → Refused |
| [Assumption](assumption.md) | entity | InForce → Retracted |
| [Conclusion](conclusion.md) | entity | InForce → Retracted |
| [Ciphertext](ciphertext.md) | value-object | |
| [Plaintext](plaintext.md) | value-object | |
| [CipherWord](cipher-word.md) | value-object, shared kernel | |
| [Substitution](substitution.md) | value-object, shared kernel | |
| [Key](key.md) | value-object | |
| [Hint](hint.md) | value-object | |
| [WordHypothesis](word-hypothesis.md) | value-object | |
| [Contradiction](contradiction.md) | value-object | |
| [Reasoner](reasoner.md) | domain-service | |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `solving.public.solve(ciphertext, hints)` | call, returning the plaintext, a no-progress report or a refusal | the person's interface (OPEN-003) |
| `solving.public.view(cryptogram)` | query: ciphertext, cipher words, key in force, assumptions in force | English knowledge, read only |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| English knowledge | a port asking for suggestions, conclusions and contradictions | customer-supplier | solving's needs shape what the heuristics answer |

## People and roles

The person with a cryptogram is the only one who starts a solve, and it is theirs alone. One person may also be the
knowledge engineer who changes the heuristics. Nobody acts for anyone else: nothing a person makes outlives the solve
([access](../../requirements/access.md)).

## Model

```mermaid
classDiagram
  direction LR
  class Cryptogram {
    <<aggregate-root>>
  }
  Cryptogram "1" *-- "1" Ciphertext : has
  Cryptogram "1" *-- "0..*" Hint : is given with
  Cryptogram "1" *-- "0..*" Assumption : holds
  Cryptogram "1" *-- "0..*" Conclusion : holds
  Cryptogram "1" *-- "1" Key : has in force
  Cryptogram "1" *-- "0..*" CipherWord : is split into
  Cryptogram "1" --> "0..1" Plaintext : yields
  Assumption "0..*" --> "0..*" Assumption : rests on
  Conclusion "0..*" --> "1..*" Assumption : rests on
  Contradiction "0..*" --> "0..*" Assumption : rests on
  Reasoner ..> Cryptogram : works on
```

## Built as

Module `solving` of the cryptogram solver program: [hexagon](../../architecture/hexagons.md#solving), [operations and errors](../../architecture/api/cryptogram-solver.md). No data page: nothing is stored.

## Use cases here

- UC-001 Solve a cryptogram: Solving owns its rules and orchestrates it, asking English knowledge.
