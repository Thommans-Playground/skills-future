---
id: UC-001
uid: 01a2adce-110f-723e-bb7d-4deba4f1a40a
type: usecase
title: Solve a cryptogram
level: user-goal
actor: Person with a cryptogram
secondary_actors: []
contexts: [solving, english-knowledge]
concepts: [Cryptogram, Ciphertext, Plaintext, CipherWord, Substitution, Key, Hint, Assumption, Conclusion, WordHypothesis, Contradiction, Reasoner, Heuristic, Lexicon, LetterStatistics, Suggestion]
extends:
needs: []
requirement: [REQ-001, REQ-002, REQ-003, REQ-004]
realises: [FR-001, FR-002, FR-003, FR-004, FR-005, FR-006, FR-007, FR-008, FR-009, FR-010, FR-011, FR-012, FR-013, FR-014, FR-015, FR-016, FR-017, FR-018, FR-019, FR-020, FR-021, FR-022, FR-023, NFR-001, NFR-002, NFR-003, NFR-005]
status: draft
---

# UC-001: Solve a cryptogram

## Goal

The person has the English plaintext of their cryptogram, or knows for certain that the solver can make no further
progress with it.

**Trigger:** the person has a simple substitution cryptogram they want to read, perhaps with a few letters they know.

## Preconditions

- The solver has started: its heuristics and Lexicon are loaded (UC-002 step 3 passed).

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what
is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-001-analysis-class.puml) ·
[robustness](diagrams/uc-001-robustness.puml)

The person touches one command (boundary). One control, *Solve cryptogram*, runs the solve: it asks English knowledge
about the cryptogram as it stands (a system-facing boundary) and hands what comes back to the Reasoner, which decides
on the Cryptogram (entity) what to believe next. Nothing is kept after the reply.

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `solve(ciphertext, hints)` | 1 | the solver has started | a Cryptogram was made from the ciphertext and hints and ended `Solved`, `Unsolvable` or `Refused`; when `Solved`, a Plaintext was made under the key (RULE-005, RULE-009); every hint was in the key before the first assumption and stayed there (RULE-002); every assumption made names its heuristic and what it rests on (RULE-004); every retraction took exactly what rested on it (RULE-003); the key never broke RULE-001; nothing outlives the reply | AC-001-01 to AC-001-30 |

## Design

The classes that do the work, each in the core, a port or an adapter of its context's hexagon (`reference/ooad.md`).
Diagrams: [design sequence](diagrams/uc-001-design-sequence.puml) · [design class diagram](diagrams/uc-001-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `solve` | SolveCryptogramService | application | controller | it is the use case; it runs the loop of steps 3 to 6 |
| parse the command line into a ciphertext and hints; print the answer | `cli/solve` | driving adapter | indirection | the interface may change (OPEN-003) |
| make the Cryptogram, split it into cipher words, refuse one with no letter | Cryptogram | domain | creator, information expert | it owns its ciphertext and state |
| refuse clashing hints and apply hints to the key | Cryptogram, Key | domain | mechanism: one-to-one check | the one-to-one check is decided once, on Key |
| give a read-only view of the cryptogram as it stands | Cryptogram | domain | information expert | it holds the key, words and beliefs |
| find suggestions, conclusions and contradictions | `solving.Knowledge` and `knowledge/in_process` | port, driven adapter | mechanism: asking the heuristics | heuristics live in English knowledge; a fake drives tests |
| choose the next assumption, not one retracted on the same basis | Reasoner | domain | mechanism: choosing the next assumption | one place decides what to believe |
| record an assumption with its heuristic and basis; record a conclusion with its basis | Cryptogram | domain | mechanism: belief record | the record and the key change together |
| check the evidence for a word hypothesis before adopting it | Reasoner | domain | information expert | it holds the hypothesis and reads the view |
| retract the fault or the latest assumption with everything resting on it | Cryptogram | domain | mechanism: retraction | dependants are in its record |
| decide solved, unsolvable or limit reached | Reasoner | domain | mechanism: ending a solve | one stop rule for every solve |
| say whether a word is in the Lexicon | `solving.Knowledge` | port | mechanism: word lookup | the Lexicon is English knowledge's |
| make the plaintext keeping non-letters | Cryptogram | domain | information expert | it holds the ciphertext and key |
| report a refusal | SolveCryptogramService, `cli/solve` | application, driving adapter | mechanism: refusals | one way to refuse, everywhere |
| one solve at a time, heuristics asked in turn | SolveCryptogramService | application | mechanism: one solve at a time | no shared state to guard |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing: one solve in one process holds its Cryptogram in memory |
| What else runs at the same time? | Another person's solve runs in its own process and shares nothing but the read-only word list. UC-002 changes heuristics only in the program's code, which a running solve never sees: it uses the heuristics loaded at its start. Inside a solve, heuristics are asked one after another, so none sees the key half-changed by a retraction (mechanism: one solve at a time). |
| How consistent is it? | the Cryptogram is changed only by the Reasoner, one step at a time; a retraction and its dependants leave together |
| What if a part crashes mid-way? | nothing is kept, so nothing is half-saved; the person runs the solve again |
| What does the actor see while waiting? | nothing until the reply; how long a solve may take is open (OPEN-001) |
| What does it cost? | time grows with the number of assumptions; the assumption limit bounds it (NFR-001, value unknown) |
| Pattern and decision | Blackboard (the Cryptogram is the blackboard, heuristics the knowledge sources, the Reasoner the control) with dependency-directed backtracking from truth maintenance; no ADR yet |
| Modes | none: one command; no key or screen changes meaning |

## Main success scenario

1. The person hands over the ciphertext, with any hints, each a ciphertext letter and the plaintext letter it stands
   for.
2. The system checks that the ciphertext holds a letter and that the hints keep the key one to one (RULE-001), splits
   the ciphertext into cipher words, and puts every hint in the key (RULE-002).
3. The system asks the heuristics about the cryptogram as it stands, and makes an assumption on the most promising
   suggestion not already retracted on the same basis (RULE-006), recording the heuristic that suggested it and the
   assumptions and conclusions it rests on (RULE-004).
4. The system works out the assumption's consequences across the whole cryptogram: the plaintext letter stands for
   the ciphertext letter everywhere, and each conclusion the heuristics draw is recorded with what it rests on.
5. The system checks for a contradiction: a ciphertext letter with two plaintext letters, a plaintext letter for two
   ciphertext letters (RULE-001), or a cipher word that can become no word in the Lexicon (RULE-007). It finds none.
6. The system repeats steps 3 to 5 until every ciphertext letter has a plaintext letter and every word is in the
   Lexicon (RULE-005).
7. The system returns the plaintext, with every character that is not a letter in its place (RULE-009).

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-001-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[how the cryptogram moves](diagrams/uc-001-state.puml) · [Cryptogram lifecycle](../../ontology/solving/diagrams/cryptogram-states.puml) ·
[Assumption lifecycle](../../ontology/solving/diagrams/assumption-states.puml)

```mermaid
flowchart TD
  S1["1. Hand over ciphertext and hints"] --> S2["2. Check, split, apply hints"]
  S2 --> S3["3. Make the most promising assumption"]
  S3 --> S4["4. Work out consequences"]
  S4 --> S5["5. Check for contradiction"]
  S5 --> S6{"6. Solved?"}
  S6 -- no --> S3
  S6 -- yes --> S7["7. Return the plaintext"]
  S2 -- "2a, 2b, 2c" --> R["Refused, with the reason"]
  S3 -- "3a word hypothesis" --> S3
  S3 -- "3b stuck" --> B["Retract the latest assumption"] --> S3
  S3 -- "3c, 3d nothing left or limit" --> U["Report: no further progress"]
  S5 -- "5a contradiction" --> F["Retract the fault and what rests on it"] --> S3
  S5 -- "5b hints alone at fault" --> U
```

## Extensions

- **2a.** The ciphertext holds no letter: the system refuses it, "The cryptogram has no letters to solve.", and the
  cryptogram ends `Refused`.
- **2b.** Two hints clash, one ciphertext letter given two plaintext letters or two ciphertext letters given one: the
  system refuses the hints, naming both, such as "These hints cannot both be true: C=O and C=E.", and the cryptogram
  ends `Refused` (OPEN-007).
- **2c.** A hint is not one letter, `=`, one letter: the system refuses it, "A hint is written as C=O.", and nothing
  is solved.
- **3a.** The most promising suggestion is a word hypothesis, such as "this cipher word is THE": the system first
  checks the evidence for it elsewhere in the cryptogram. If any other cipher word would become no word in the
  Lexicon, it drops the hypothesis without making an assumption and goes back to step 3; otherwise it makes one
  assumption for each new letter, each coming from the hypothesis (OPEN-012), and goes on at step 4.
- **3b.** No promising suggestion is left and an assumption is in force (stuck): the system retracts the latest
  assumption and everything that rests on it (RULE-003), keeps every hint (RULE-002), and goes back to step 3.
- **3c.** No promising suggestion is left and no assumption is in force: the system stops and reports "No further
  progress can be made.", and the cryptogram ends `Unsolvable` (OPEN-002).
- **3d.** The number of assumptions made reaches the limit (NFR-001; its value is OPEN-001): the system stops and
  reports "No further progress can be made.", and the cryptogram ends `Unsolvable`.
- **5a.** A contradiction is found: the system retracts the latest assumption it rests on and everything that rests
  on that assumption, keeps everything else and every hint (RULE-003, OPEN-014), and goes back to step 3.
- **5b.** A contradiction rests on hints alone, with no assumption to retract: the system stops and reports "No
  further progress can be made.", and the cryptogram ends `Unsolvable`; the hints stay as given (RULE-002).

## Postconditions

- On success: the person has the plaintext; the record names, for every assumption made, its heuristic, what it
  rested on and whether it was retracted and why; nothing is kept once the reply is given.
- On any failure: the person has the refusal or the no-progress report; nothing is kept.

## Business rules

- RULE-001 the key is one to one; RULE-002 hints come first and are never retracted; RULE-003 retraction takes exactly
  what rests on it; RULE-004 every assumption names its heuristic; RULE-005 solved means fully keyed and all English;
  RULE-006 no assumption again on the same basis; RULE-007 a word that can be no English word is a contradiction;
  RULE-009 the plaintext keeps everything but letters; RULE-010 only the Reasoner changes what is believed.

## Acceptance criteria

In [UC-001.feature](UC-001.feature). The criteria that look inside a solve read its belief record, which the person
can ask the command to print.

## Open questions

- OPEN-001: speed and capacity targets, and the assumption limit
- OPEN-002: what the no-progress report holds beyond saying so
- OPEN-007: clashing hints
- OPEN-008: what counts as solved
- OPEN-010: the test set
- OPEN-012: a word hypothesis as one or several assumptions
- OPEN-013: which words the Lexicon holds
- OPEN-014: which assumption is at fault

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Is applying hints part of solving, or its own use case? | part of solving: no goal on its own | assumed: part of solving |
| 2026-12-25 | May the person see the record of assumptions? | yes, on request: the criteria inside a solve need it | assumed: yes, on request |
| 2026-12-25 | Can the person find or list by anything they set (hints)? | no: nothing is kept between solves | assumed: no |
| 2026-12-25 | Should a solve stop at an assumption limit, as well as when nothing is left? | yes: it bounds the time of a solve | assumed: yes; the limit's value is OPEN-001 |
| 2026-12-25 | Examples under REQ-001 and REQ-004: adopt as criteria? | adopt all but "change a hint", which is a new solve | assumed: as recommended |
| 2026-12-25 | The whole life of a Cryptogram: change or remove one after the reply? | out: each solve stands alone | assumed: out |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-001 first? | yes | assumed: not run; no one to approve the token cost |
