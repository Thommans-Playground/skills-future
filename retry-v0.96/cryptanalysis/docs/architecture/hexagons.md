---
uid: 01a2adc8-7ab7-7037-8772-58d444b2868b
type: architecture
updated: 2026-12-25
status: draft
---

# Hexagons: one per bounded context

Two hexagons, one per context in the [ontology](../ontology/README.md), built as two modules of one program that the
person runs on their own computer (CTX-001, CTX-002). Nothing is kept between solves, so there is no store.

```mermaid
flowchart LR
  CLI["command line (driving adapter)"] --> SP(["solving.Solve"])
  subgraph SOL["Solving hexagon (core)"]
    SP --> R["Reasoner + Cryptogram"]
    R --> KP(["solving.Knowledge"])
  end
  KP --> KA["in-process knowledge adapter"]
  KA --> CP(["english_knowledge.Consider"])
  subgraph ENG["English knowledge hexagon (supporting)"]
    CP --> H["Heuristics, Lexicon, LetterStatistics"]
    H --> WP(["english_knowledge.WordSource"])
  end
  WP --> WL["word-list file adapter"]
```

## Context map as ports and adapters

| From | To | Relationship (from the ontology) | Port, owned by | Adapter | Why |
|---|---|---|---|---|---|
| Solving | English knowledge | customer-supplier (English knowledge supplies) | `solving.Knowledge`, Solving; served by `english_knowledge.Consider`, English knowledge | `knowledge/in_process`: a plain call in the same process | Solving's needs shape what the heuristics answer; a fake knowledge adapter lets the Reasoner be tested with chosen suggestions |
| Solving | English knowledge | shared kernel | none: Substitution, CipherWord and the read-only CryptogramView are one small module both import | none | both speak of letters, pairings and cipher words the same way; changed only together |

## Shared mechanisms

| Mechanism | Broad (analysis) | How (design) | Lives in | Hexagons | Use cases |
|---|---|---|---|---|---|
| belief record | every hint, assumption and conclusion is kept with what it rests on and what suggested it (RULE-002, RULE-004) | the Cryptogram holds an ordered list of assumptions and conclusions, each with `restsOn` and `suggestedBy`; the key is worked out from those in force, never stored apart | core policy: Cryptogram | Solving | UC-001 |
| retraction | a retraction takes exactly what rests on the retracted assumption (RULE-003); the latest assumption a contradiction rests on is at fault (OPEN-014) | `Cryptogram.retract(assumption, because)` walks `restsOn` backwards and marks each dependant retracted in one change | core policy: Cryptogram | Solving | UC-001 |
| one-to-one check | the key never breaks RULE-001 | `Key.with(substitution)` refuses a pairing that clashes, returning the clash as a Contradiction | core policy: Key | Solving | UC-001 |
| asking the heuristics | every heuristic is asked about the cryptogram as it stands; what comes back (suggestions, conclusions, contradictions) goes to the Reasoner, which alone decides (RULE-010) | the solving application service calls `solving.Knowledge.consider(view)`, `check(hypothesis, view)` and `allWordsKnown(view)` and hands the answers to `Reasoner.decide`; heuristics see only the read-only CryptogramView and never change it | port `solving.Knowledge`, adapter `knowledge/in_process` | Solving, English knowledge | UC-001, UC-002 |
| choosing the next assumption | the most promising suggestion not already retracted on the same basis is made next (RULE-006) | the Reasoner sorts suggestions by strength and skips any retracted on the same basis | core policy: Reasoner | Solving | UC-001 |
| ending a solve | every solve ends: solved (RULE-005), unsolvable, or stopped at the assumption limit (NFR-001, NFR-002) | the Reasoner's loop stops when RULE-005 holds, when nothing is left to retract, or when the assumption limit is reached; the limit's value is unknown (OPEN-001) and set in one place | core policy: Reasoner | Solving | UC-001 |
| refusals | a refused cryptogram changes nothing and says why | a `Refused(code, reason)` result; the command line prints the reason and exits with a non-zero code ([API](api/cryptogram-solver.md)) | core policy, command-line adapter | Solving | UC-001, UC-002 |
| word lookup | words are looked up in the one Lexicon, by length and pattern | `Lexicon.matching(pattern)` over words loaded once at start through `english_knowledge.WordSource` | port `english_knowledge.WordSource`, adapter `words/file` | English knowledge | UC-001 |
| one solve at a time | one solve runs in one process, and heuristics are asked one after another, so nothing changes a cryptogram while a heuristic reads it | a single thread; no locking | core policy: Reasoner | Solving | UC-001 |
| heuristic catalogue | every heuristic is found in one catalogue with its kind and source, names unique (RULE-008, RULE-011), so adding one touches nothing outside the heuristics (NFR-004) | each heuristic is one class in the heuristics package, registered in the package's own catalogue; the catalogue is checked when the program starts and refuses to start on a heuristic with no source or a name used twice | core policy: English knowledge | English knowledge | UC-002 |

## Solving

**Kind:** core · **Built as:** module `solving` in the cryptogram solver program

### Why this hexagon

The key, hints, assumptions and conclusions must agree at every step, so they change together in one aggregate; the
blackboard and its control are one unit in the blackboard architecture, and beliefs with their justifications are one
network in truth maintenance systems ([Solving](../ontology/solving/README.md)). A module, not a service: one person,
one process, nothing kept, and every call to the heuristics would otherwise cross a network many times per solve.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| Cryptogram | its ciphertext, hints, assumptions, conclusions and key; held in memory for one solve, never saved | RULE-001, RULE-002, RULE-003, RULE-004, RULE-005, RULE-006, RULE-007, RULE-009, RULE-010 | [Cryptogram](../ontology/solving/cryptogram.md#lifecycle), [Assumption](../ontology/solving/assumption.md#lifecycle), [Conclusion](../ontology/solving/conclusion.md#lifecycle) |

Domain services: Reasoner, which decides what to believe next, retracts, and decides solved or unsolvable. Events it
publishes: none.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `solving.Solve` | driving | call | solve a ciphertext with hints: plaintext, no-progress report or refusal, with the belief record | command-line adapter; tests | the command line now, a library call or another front end later (OPEN-003) |
| `solving.Knowledge` | driven | call | suggestions, conclusions and contradictions for a cryptogram as it stands; the evidence for a word hypothesis; whether every word is known | SolveCryptogramService | a fake in tests, to drive backtracking with chosen suggestions |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `cli/solve` | `solving.Solve` | Python command line (assumed, OPEN-003) | reads the ciphertext and `C=O` hints; prints the plaintext, or the report, and the belief record on request |
| `knowledge/in_process` | `solving.Knowledge` | plain Python call to `english_knowledge.Consider` | no translation: the shared kernel |

## English knowledge

**Kind:** supporting · **Built as:** module `english_knowledge` in the cryptogram solver program

### Why this hexagon

Heuristics change for a different reason and by a different person (the knowledge engineer) than the solving core,
and must be added one at a time (NFR-004): the knowledge sources of the blackboard architecture, the knowledge base of
an expert system ([English knowledge](../ontology/english-knowledge/README.md)). A module, not a service, for the same
reasons as Solving.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| Heuristic | its source; written in code, changed through the project's review, never at run time | RULE-008, RULE-011 | none |
| Lexicon | its words and their frequencies, loaded once at start | RULE-005, RULE-007 (looked up by Solving through `solving.Knowledge`) | none |

Domain services: none. Events it publishes: none.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `english_knowledge.Consider` | driving | call | ask every heuristic about a CryptogramView; ask whether a word is in the Lexicon | Solving's `knowledge/in_process` adapter | Solving's customer-supplier edge; tests call it directly |
| `english_knowledge.ListHeuristics` | driving | call | every heuristic in the catalogue with its kind and sources | `cli/heuristics`; tests | the command line now; a test reads the catalogue directly |
| `english_knowledge.WordSource` | driven | call | the English words and their frequencies | Lexicon, at start | a small word list in tests; the real list is still to be chosen (OPEN-013) |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `cli/heuristics` | `english_knowledge.ListHeuristics` | Python command line (assumed, OPEN-003) | prints one line per heuristic: name, kind, sources |
| `words/file` | `english_knowledge.WordSource` | a plain-text word list with frequencies, read from a file kept with the program | which list is open (OPEN-013) |

## Choices still open

| Adapter | Hexagon | What must be chosen | Waits for | Decision |
|---|---|---|---|---|
| `cli/solve` | Solving | how the person hands over a cryptogram and reads the result: command line, library, page | OPEN-003 | /vbench:adr, not started (assumed: command line for now) |
| `words/file` | English knowledge | which English word list, its size, and whether names are in it | OPEN-013 | /vbench:adr, not started |
