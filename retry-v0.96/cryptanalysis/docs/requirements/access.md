---
updated: 2026-12-25
status: draft
---

# Who may do what

One matrix for the system. Read with [context](context.md) for the actors and [system](system.md) for NFR-005.
The solver runs on the person's own computer with no sign-in (CTX-001, assumed), so roles are told apart by what
they are given, not by a check at run time. 

## Roles

| Role | Who holds it | How they get it | How the system knows | From |
|---|---|---|---|---|
| Person with a cryptogram | whoever runs the solver | by running it | it does not: anyone running it holds this role | REQ-001, CTX-001 |
| Knowledge engineer | whoever changes the solver's heuristics | by changing the heuristics kept with the solver, under the project's review | it does not: the change is made outside a solve | REQ-005, CTX-009 |
| Expert solver | a domain expert whose solving is recorded | asked by the knowledge engineer | never uses the solver | REQ-005 |

One person may hold both the first two roles. Nobody acts for anyone else: there is no delegation, since nothing a
person makes outlives their solve.

## What each role may do

| Use case or action | Person with a cryptogram | Knowledge engineer | Criterion |
|---|---|---|---|
| UC-001 Solve a cryptogram, with hints | own: their own solve only | as a person with a cryptogram | AC-001-01 |
| UC-002 Record an expert's heuristic: add, change or remove one | — | all | AC-002-04 |

## What "own" means

| Record | A person owns it when |
|---|---|
| A solve: the cryptogram, its hints, its assumptions and its result | they started it; it ends with their solve |

## Refusals

- There is no sign-in, so nothing is refused by role. A heuristic cannot be changed during a solve: a solve reads the
  heuristics as they stood when it started (assumed).

## Open questions

- OPEN-005: who the expert solvers are, and how their heuristics are recorded
