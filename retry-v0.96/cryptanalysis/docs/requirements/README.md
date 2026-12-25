# Requirements

One row for each current requirement. Each capability has one file; [system.md](system.md) applies everywhere.
Read them against [context.md](context.md); who may do what is in [access.md](access.md).

## [Cryptogram solving](cryptogram-solving.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-001 | Accept a cryptogram as a string | Must | Draft |
| FR-002 | Return the plaintext when solved | Must | Draft |
| FR-003 | Report when no further progress can be made | Must | Draft |
| FR-004 | Solved means every letter assigned, every word English | Must | Draft |
| FR-005 | Refuse a cryptogram with no letter | Should | Draft |
| FR-006 | Accept hints: cipher letter and plain letter | Must | Draft |
| FR-007 | Apply hints before any assumption | Must | Draft |
| FR-008 | Refuse clashing hints, naming them | Must | Draft |
| FR-009 | Never retract a hint while backtracking | Must | Draft |
| FR-010 | Make the most promising assumption | Must | Draft |
| FR-011 | Work out an assumption's consequences | Must | Draft |
| FR-012 | Record assumptions and what rests on them | Must | Draft |
| FR-013 | On contradiction, retract the fault and what rests on it | Must | Draft |
| FR-014 | When stuck, retract the latest assumption and try another | Must | Draft |
| FR-015 | Record the heuristic behind each assumption | Must | Draft |
| FR-016 | Check the evidence for a word hypothesis first | Should | Draft |
| FR-017 | Suggest from likely short words | Must | Draft |
| FR-018 | Suggest words fitting a letter pattern | Must | Draft |
| FR-019 | Rank by letter frequency, vowels and consonants | Must | Draft |
| FR-020 | Judge by letter pairs, doubles included | Should | Draft |
| FR-021 | Suggest from prefixes and suffixes | Should | Draft |
| FR-022 | A word that can be no English word is a contradiction | Must | Draft |
| FR-023 | Judge by English grammar | Should | Draft |
| FR-024 | Keep each heuristic's source | Should | Draft |
| NFR-001 | No exhaustive search: assumptions per solve under a limit | Must | Draft |
| NFR-002 | Every solve ends | Must | Draft |
| NFR-003 | Solves enough of the test set | Should | Draft |
| NFR-004 | A heuristic can be added alone | Should | Draft |

## [System-wide](system.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| NFR-005 | No action outside producing text | Must | Draft |
