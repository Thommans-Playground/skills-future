---
updated: 2026-12-25
status: draft
---

# System context

What every requirement is read against. Draft: every fact marked `assumed` was settled without anyone to ask.

## Purpose

The cryptogram solver turns a cryptogram, enciphered with one simple substitution cipher, back into its English
plaintext. It does so by reasoning as a skilled human solver does, not by trying every key.

## Scope and boundary

Notice what is inside the box: that is ours to specify. Every arrow crossing its edge needs requirements.

```mermaid
flowchart LR
  P["Person with a cryptogram"]
  K["Knowledge engineer"]
  X["Expert solver"]
  subgraph S["Cryptogram solver (what we build)"]
    C["Cryptogram solving"]
    H["Heuristics about English"]
  end
  P -- "cryptogram, hints" --> C
  C -- "plaintext or no-progress report" --> P
  C -- "uses" --> H
  X -- "solves aloud" --> K
  K -- "records heuristics" --> H
```

- **In scope:** taking a cryptogram and its hints, solving it by assumption and backtracking with knowledge of
  English, and returning the plaintext or a report that no further progress can be made; holding heuristics recorded
  from expert solvers.
- **Out of scope:** other cipher types (transposition, polyalphabetic and so on); plaintext in other languages;
  keeping cryptograms or results between solves (assumed); any action outside producing text.
- **External systems:** none named.

## Operating environment

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-001 | One person at a time hands over one cryptogram and reads the result, on a computer they run the solver on themselves; the interface is not given (OPEN-003) | all | [brief note](../notes/2026-12-25-cryptanalysis-brief.md); OPEN-003 | assumed |
| CTX-002 | The person who uses the solver also starts and stops it; there is no service operator, nothing is kept between solves, so nothing needs backing up or restoring, and failures are seen by that person in the result | all | not in the brief | assumed |

## Constraints

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-003 | Only simple (single) substitution ciphers: each ciphertext letter stands for exactly one plaintext letter, and no two ciphertext letters stand for the same plaintext letter | all | [brief](../references/2026-12-25-cryptanalysis-brief.md), Constraints | checked |
| CTX-004 | The plaintext is English, written in the 26 letters A to Z | all | brief, Constraints and Quality targets | checked |
| CTX-005 | Exhaustive search is ruled out: there are 26! (about 4.03 x 10^26) possible substitutions | all | brief, Quality targets | checked |
| CTX-006 | The solver should never be actively dangerous; read here as: it only reads the cryptogram, the hints and its own knowledge, and only writes its result (OPEN-006) | all | brief, Quality targets | assumed |

## Assumptions and dependencies

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-007 | Only letters are enciphered: word breaks, punctuation and other characters stand as in the plaintext (OPEN-004) | all | the brief's word-level heuristics (one-letter words, S?ALL) need word breaks | assumed |
| CTX-008 | A letter may stand for itself; the solver does not rule it out (OPEN-004) | all | not settled by the brief | assumed |
| CTX-009 | The heuristics come from the brief and from expert solvers, recorded by a knowledge engineer; no expert is named yet (OPEN-005) | all | brief, Users and outside systems | assumed |

## Open questions

- OPEN-001: speed, accuracy and capacity targets
- OPEN-003: user interface and platform
- OPEN-004: form of the ciphertext
- OPEN-005: who the domain experts are
- OPEN-006: meaning of "never actively dangerous"
