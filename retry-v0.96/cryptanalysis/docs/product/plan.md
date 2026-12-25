---
uid: 01a2adc0-4618-7dee-b151-271ab6beead9
type: product
updated: 2026-12-25
status: draft
---

# Plan

Draft from the requests REQ-001 to REQ-005, before requirements; run again once use cases exist. Priorities are
proposed, not decided: nobody could be asked.

## Story map

The person's activities in order, and the expert's beside them.

| | Hand over a cryptogram | Fix what is known | Work it out | Get the result | Expert: pass on know-how |
|---|---|---|---|---|---|
| First slice | give the ciphertext as a string (REQ-001) | give hints, applied before any guess (REQ-002) | guess, follow consequences, backtrack with a record of assumptions, using short words, word patterns and the one-to-one rule (REQ-003, REQ-004) | read the plaintext, or a report that no more progress can be made (REQ-001) | heuristics from the brief written into the knowledge (REQ-004) |
| Next | | | letter frequency, double letters, letter combinations, prefixes and suffixes (REQ-004) | | heuristics recorded from expert solvers (REQ-005) |
| Later | | | spelling, word structure and grammar; reasoning back from a hypothesis to its evidence (REQ-003, REQ-004) | | |

## What breaks without each part

| Part | Without it, the user | First slice, later or drop |
|---|---|---|
| Accepting a cryptogram (REQ-001) | cannot start | first slice |
| Hints (REQ-002) | gets a slower solve, still finishes | first slice: thin, and settles the start state (OPEN-007) |
| Assumptions with backtracking (REQ-003) | gets stuck at the first wrong guess | first slice |
| English knowledge (REQ-004) | gets no guesses at all | first slice, a few kinds only |
| Recording experts' heuristics (REQ-005) | notices nothing at first | later |

## What comes before what

Accepting a cryptogram with its hints comes first; solving builds on it; recording experts' heuristics only adds
knowledge to a solver that already runs.

## Priorities

| Item | ID | Must, Should, Could, Won't | Why |
|---|---|---|---|
| Solve a cryptogram, or report no progress | REQ-001 | Must | the product's one job |
| Apply hints | REQ-002 | Must | named in the brief's must-do list; cheap |
| Assumption, consequence and backtracking with a record | REQ-003 | Must | without it a wrong guess ends the solve |
| English knowledge: short words, patterns, one-to-one rule, frequency | REQ-004 | Must | without some knowledge there is no guess |
| English knowledge: grammar and sentence sense | REQ-004 | Should | catches nonsense the word checks miss; costlier |
| Record heuristics from expert solvers | REQ-005 | Should | improves the knowledge; nothing breaks without it at first |
| Other cipher types | REQ-001 (out of scope) | Won't | excluded by the brief: simple substitution only |

## Riskiest assumptions

| Assumption | Cheapest test, and its kind | What would change the plan |
|---|---|---|
| Heuristics with backtracking solve typical cryptograms without exhaustive search | proof of concept on the solving core with a few published cryptograms | if most stall, add knowledge kinds from Next into the first slice, or add asking for a hint when stuck (OPEN-002) |
| A test can tell a solved cryptogram from nonsense | proof of concept: word-list check on solved and half-solved texts | if it cannot, "solved" needs the person's confirmation (OPEN-008) |
| Expert solvers can be found and their heuristics recorded | one think-aloud session with one solver | if none, the knowledge stays the brief's heuristics and REQ-005 waits |

## Hypotheses

> We believe solving by assumption and backtracking with English knowledge for a person with a cryptogram will lead to
> the correct plaintext without exhaustive search. We will know we are right when the share of a test set solved
> correctly reaches a threshold agreed before the test (unknown, OPEN-001). We will check it by a proof of concept.

| # | Hypothesis | Risk if wrong, and why that level | Threshold | Test | Compared with |
|---|---|---|---|---|---|
| 1 | reasoning solves typical cryptograms without exhaustive search | high: the whole product rests on it (REQ-003) | unknown, agreed before the test (OPEN-001) | proof of concept on published cryptograms | baseline only |
| 2 | a word-list check tells solved from unsolved | medium: the stop rule rests on it (OPEN-008) | unknown | proof of concept on solved and part-solved texts | baseline only |

## Suggested changes

- For `/vbench:requirements`: take each request's priority from the table above; record the brief's constraints and
  "never actively dangerous" as context facts.
