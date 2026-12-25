# Open items

Questions, decisions, actions, risks, concerns and accepted limitations still to settle.

<!-- Kind: question | decision | action | risk | concern | limitation. A limitation's What also gives its impact,
     why it was accepted, the way out in steps, and when to revisit it. -->

| ID | Kind | What | Owner | Due | From |
|---|---|---|---|---|---|
| OPEN-001 | question | No response-time, accuracy or capacity targets are given: how fast must a cryptogram be solved, how many should be solved, and how long may one be? (REQ-001) | none | | [note](../notes/2026-12-25-cryptanalysis-brief.md) |
| OPEN-002 | question | How should the system behave when it is stuck, beyond reporting it: return the partial solution, ask for a hint, or something else? (REQ-001, REQ-003) | none | | [note](../notes/2026-12-25-cryptanalysis-brief.md) |
| OPEN-003 | question | No user interface or platform is given: how does the person hand over a cryptogram and read the result? (REQ-001) | none | | [note](../notes/2026-12-25-cryptanalysis-brief.md) |
| OPEN-004 | question | Form of the ciphertext: are word breaks and punctuation kept, may a letter stand for itself, and what is done with characters that are not letters? (REQ-001) | none | | [note](../notes/2026-12-25-cryptanalysis-brief.md) |
| OPEN-005 | question | Who are the domain experts that supply the solving heuristics, and how are their heuristics recorded? (REQ-005) | none | | [note](../notes/2026-12-25-cryptanalysis-brief.md) |
| OPEN-006 | question | What does "never actively dangerous" mean for a system that only reads and writes text? | none | | [note](../notes/2026-12-25-cryptanalysis-brief.md) |
| OPEN-007 | question | What happens when a hint contradicts another hint or the one-to-one rule of the cipher? (REQ-002) | none | | [note](../notes/2026-12-25-cryptanalysis-brief.md) |
| OPEN-008 | question | How does the system know a cryptogram is solved: every letter assigned, every word a known English word, or something else? (REQ-001) | none | | [note](../notes/2026-12-25-cryptanalysis-brief.md) |
| OPEN-009 | question | Is there a commercial aim, or is the solver a demonstration system? Assumed: a demonstration system with no commercial aim (not asked). Affects the strategy's unit economics. | none | | [strategy](../product/strategy.md) |
| OPEN-010 | action | Put together a test set of simple substitution cryptograms with known plaintexts, hint-free and with hints, short and long; NFR-001, NFR-002 and NFR-003 are checked against it. | none | | [requirements](../requirements/cryptogram-solving.md) |
| OPEN-011 | risk | Riskiest assumption from the product plan: heuristics with backtracking may not solve typical cryptograms without exhaustive search (NFR-001, NFR-003). Cheapest test: a proof of concept on the solving core with a few published cryptograms. | none | | [plan](../product/plan.md) |
| OPEN-012 | question | Is an adopted word hypothesis one assumption, or one assumption per new letter? Assumed: one per new letter, each coming from the hypothesis (FR-010, FR-016). | none | | [Assumption](../ontology/solving/assumption.md) |
| OPEN-013 | question | Which English word list is the Lexicon, how many words, and are names and other proper nouns in it? A message with a word not in it cannot pass the solved test (FR-004, FR-022). | none | | [Lexicon](../ontology/english-knowledge/lexicon.md) |
| OPEN-014 | question | When a contradiction is found, which assumption is at fault? Assumed: the latest assumption it rests on (FR-013). | none | | [RULE-003](../ontology/solving/RULE-003-retract-what-rests-on-it.md) |

## Closed

| ID | What | Outcome | Date |
|---|---|---|---|
