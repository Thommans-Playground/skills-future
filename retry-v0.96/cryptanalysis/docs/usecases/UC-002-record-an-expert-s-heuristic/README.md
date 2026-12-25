---
id: UC-002
uid: 01a2adce-1113-702e-8fc8-e3be0c2db703
type: usecase
title: Record an expert's heuristic
level: user-goal
actor: Knowledge engineer
secondary_actors: [Expert solver]
contexts: [english-knowledge, solving]
concepts: [Heuristic, HeuristicSource, Lexicon, LetterStatistics, Suggestion, Assumption]
extends:
needs: [UC-001]
requirement: [REQ-005]
realises: [FR-024, FR-015, NFR-004]
status: draft
---

# UC-002: Record an expert's heuristic

## Goal

A heuristic taken from an expert solver's recorded session is in the solver's catalogue with its source, and the
solver uses it, so the solver works the way that expert does.

**Trigger:** the knowledge engineer has a heuristic from a recorded session in which an expert solver solved
cryptograms aloud (OPEN-005).

## Preconditions

- The knowledge engineer can change the solver's heuristics through the project's review (access: knowledge engineer).
- The expert's session is recorded, with the expert named by role and the date.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what
is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-002-analysis-class.puml) ·
[robustness](diagrams/uc-002-robustness.puml)

The knowledge engineer touches the heuristics package (outside the running solver) and one command, `heuristics`
(boundary). One control, *List heuristics*, loads the catalogue, which checks each Heuristic (entity) has a source
and a unique name, and lists them.

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `listHeuristics()` | 2 | the heuristic is in the catalogue | the catalogue was checked: every heuristic names at least one source and no name is used twice (RULE-008, RULE-011); each heuristic was listed with its kind and sources; nothing changed | AC-002-01, AC-002-02, AC-002-03, AC-002-06, AC-002-07 |

Step 4 is UC-001's `solve(ciphertext, hints)`, unchanged; AC-002-05 and AC-002-06 are proved through it. Step 1 is
work in the code, not an operation of the running solver; AC-002-04 is proved by reviewing that change.

## Design

The classes that do the work, each in the core, a port or an adapter of its context's hexagon (`reference/ooad.md`).
Diagrams: [design sequence](diagrams/uc-002-design-sequence.puml) · [design class diagram](diagrams/uc-002-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `listHeuristics` | ListHeuristicsService | application | controller | it is the system operation |
| print one line per heuristic; print a refusal | `cli/heuristics` | driving adapter | indirection | the interface may change (OPEN-003) |
| hold every heuristic; refuse a missing source or a name used twice | HeuristicCatalogue | domain | mechanism: heuristic catalogue | decided once, checked at every start |
| know its own name, kind and sources | Heuristic | domain | information expert | it holds them |
| use the new heuristic in a solve | UC-001's design | application, domain | mechanism: asking the heuristics | nothing new: the catalogue is what `english_knowledge.Consider` asks |
| keep the change inside the heuristics package | the heuristics package | domain | mechanism: heuristic catalogue | NFR-004 |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing: the catalogue is read once at start and never changed while the program runs |
| What else runs at the same time? | A solve (UC-001) that started before the change keeps the heuristics it loaded; the change reaches only solves started after it. Two knowledge engineers changing heuristics at once meet in the project's review, not in the solver. |
| How consistent is it? | the catalogue is checked whole at every start; a bad entry stops the program before any solve |
| What if a part crashes mid-way? | nothing is kept; the change is in the code under review |
| What does the actor see while waiting? | the listing, or the refusal naming the heuristic |
| What does it cost? | one check of the catalogue at each start |
| Pattern and decision | Plug-in catalogue of knowledge sources (blackboard architecture); no ADR yet |
| Modes | none |

## Main success scenario

1. The knowledge engineer writes the heuristic as one new entry in the heuristics package: its name, its kind, what
   it suggests, concludes or finds contradictory, and its source, the expert's session by role and date.
2. The knowledge engineer asks the solver to list its heuristics.
3. The system loads the catalogue, checks that every heuristic names at least one source (RULE-008) and that no name
   is used twice (RULE-011), and lists each heuristic with its kind and sources, the new one among them.
4. The knowledge engineer solves a cryptogram on which the heuristic applies (UC-001), and sees the new heuristic
   named by the assumptions it suggested.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-002-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. Write the heuristic with its source"] --> S2["2. Ask for the list"]
  S2 --> S3["3. Check and list the catalogue"]
  S3 --> S4["4. Solve a cryptogram (UC-001)"]
  S1 -- "1a change, 1b remove" --> S2
  S3 -- "3a no source, 3b name used twice" --> R["Refuses to start, naming the heuristic"]
```

## Extensions

- **1a.** The knowledge engineer changes an existing heuristic, keeping its sources and adding the new session: the
  flow goes on at step 2, and the listing shows the changed heuristic with every source.
- **1b.** The knowledge engineer removes a heuristic: the flow goes on at step 2; the listing no longer shows it, and
  no assumption in a later solve names it.
- **3a.** A heuristic names no source: the system does not start and says "Heuristic <name> names no source."
- **3b.** Two heuristics share a name: the system does not start and says "Two heuristics are named <name>."

## Postconditions

- On success: the heuristic is in the catalogue with its kind and source, and later solves use it.
- On any failure: the solver does not start, so no solve uses a heuristic without a source or with a shared name.

## Business rules

- RULE-008 every heuristic has a source; RULE-011 heuristic names are unique; RULE-004 every assumption names its
  heuristic.

This use case changes no lifecycle state: Heuristic has none, so there is no state diagram.

## Acceptance criteria

In [UC-002.feature](UC-002.feature).

## Open questions

- OPEN-005: who the expert solvers are, and how their sessions are recorded

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Is a heuristic added while the solver runs, or in its code? | in its code, under the project's review | assumed: in its code |
| 2026-12-25 | Are change and remove part of this use case? | yes, as extensions | assumed: yes |
| 2026-12-25 | Can the knowledge engineer find or list heuristics by kind or source? | listing all with kind and source is enough | assumed: list all, no filter |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-002 first? | yes | assumed: not run; no one to approve the token cost |
