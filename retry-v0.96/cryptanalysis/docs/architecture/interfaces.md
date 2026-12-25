---
uid: 01a2adc8-7ab7-7711-b79c-5b125ce6b336
type: architecture
updated: 2026-12-25
status: draft
---

# Interfaces

The solver is one program in one process on the person's own computer: there is no edge, no network and no outside
provider. Every connection is in process.

## Into the system

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I1 | the person, at a terminal | `cli/solve` | command line | text: ciphertext and `C=O` hints | none: the person runs it on their own computer (CTX-001) | yes: the command line parses text into a ciphertext and hints | hand over a cryptogram (OPEN-003) |

## Inside: layer to layer

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I2 | `cli/solve` | `solving.Solve` | in process | Ciphertext, Hint | none: one process | no | start a solve |
| I3 | Reasoner | `english_knowledge.Consider`, through `knowledge/in_process` | in process | CryptogramView, Suggestion | none: one process | no: shared kernel | ask the heuristics |
| I4 | Lexicon | word-list file, through `words/file` | file read | text lines | none: a file kept with the program | yes: `words/file` turns lines into words with frequencies | load the words once at start |

## Checks

- Nothing crosses a zone, so no TLS is needed.
- The word-list file is the only thing read besides the input (NFR-005).

## Open questions

- OPEN-003: user interface and platform
- OPEN-013: which word list
