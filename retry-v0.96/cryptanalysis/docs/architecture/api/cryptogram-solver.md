---
uid: 01a2adc8-7ab2-716a-bec2-7528374e9084
type: architecture
service: cryptogram-solver
contract: none yet; the command line's usage text will be the contract
updated: 2026-12-25
status: draft
---

# Cryptogram solver: operations and errors

A command-line program (assumed, OPEN-003), not an HTTP service: each operation is a command, each error a stable code
printed with its message and a non-zero exit status. Nothing is kept, so there is no data page.

## Operations

| Operation | Command | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `solve` | `solve "<ciphertext>" [--hint C=O ...] [--show-record]` | UC-001 step 1 | person with a cryptogram | exit 0: the plaintext, or exit 3: the no-progress report; the belief record when asked | yes: the same input gives the same result |
| `heuristics` | `heuristics` | UC-002 step 2 | knowledge engineer, person with a cryptogram | exit 0: one line per heuristic with its kind and sources | yes |

## Errors

| Code | Exit | When | The user sees | Logged as | Criterion |
|---|---|---|---|---|---|
| `cryptogram.no-letter` | 2 | the ciphertext holds no letter (FR-005) | "The cryptogram has no letters to solve." | nothing kept | AC-001-05 |
| `hints.clash` | 2 | two hints break the one-to-one rule (FR-008, RULE-001) | "These hints cannot both be true: C=O and C=E." naming each clashing hint | nothing kept | AC-001-07 |
| `request.invalid` | 2 | a hint is not one letter, `=`, one letter | "A hint is written as C=O." | nothing kept | AC-001-08 |
| `heuristic.no-source` | 4 | at start: a heuristic in the catalogue names no source (RULE-008) | "Heuristic <name> names no source." and the program does not start | nothing kept | AC-002-02 |
| `heuristic.duplicate-name` | 4 | at start: two heuristics share a name (RULE-011) | "Two heuristics are named <name>." and the program does not start | nothing kept | AC-002-03 |
| `internal` | 1 | anything unexpected | "Something went wrong." | the trace on standard error | none |

- The no-progress report is a result, not an error: exit 3 with the report (FR-003).
- The refused moves in the [Cryptogram lifecycle](../../ontology/solving/cryptogram.md#refused-moves) that a person
  can cause are `cryptogram.no-letter` and `hints.clash`; the others happen only inside the Reasoner.

## Events it publishes

None.

## Open questions

- OPEN-002: what the no-progress report holds beyond saying so
- OPEN-003: user interface and platform
