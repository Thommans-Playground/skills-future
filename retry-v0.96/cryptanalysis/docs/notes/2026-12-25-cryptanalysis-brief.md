---
uid: 01a2adbe-a56c-71f9-bab9-48eee71e48ae
type: note
date: 2026-12-25
with: [brief author (paraphrase of a textbook chapter's inception material)]
about: The brief for a cryptogram solver that reasons about English as a skilled human solver would.
---

# Cryptogram solver brief

## Source

- **Source:** [the brief](../references/2026-12-25-cryptanalysis-brief.md), paraphrased from a textbook chapter's
  opening and a few requirement-level facts from later sections. Author's role: the brief author; date of the
  original: unknown. Filed 2026-12-25 (today; the brief gives no date).
- **Summary:** a system that takes a cryptogram enciphered with one simple substitution cipher and turns it back into
  English plaintext by reasoning as a person does: it makes assumptions about letter substitutions, follows their
  consequences, backtracks from contradictions, and draws on many kinds of knowledge about English. Exhaustive search
  over the 26! keys is ruled out. Hints may be given with the cryptogram. No performance, interface or platform
  targets are given.

## As restated

1. **Ask:** given a cryptogram as a string, enciphered with a single simple substitution cipher, the system returns
   the original English plaintext; it stops when the cryptogram is solved, or reports that it can make no further
   progress. (Brief, "Vision" and "What the system must do")
2. **Ask:** hints given with the cryptogram, of the form "ciphertext letter C stands for plaintext letter O", are
   applied directly. (Brief, "What the system must do")
3. **Ask:** the system solves by trial and error, as a skilled human solver does: it makes a promising assumption
   about one letter substitution, works out its consequences across the message, builds further assumptions on
   earlier ones while they bring the solution closer, detects when it is stuck or has reached a contradiction, and
   backtracks by retracting the faulty assumption and everything based on it. It keeps a record of the assumptions
   made so far for this purpose, and reasons from clues to conclusions or from a hypothesis back to the evidence that
   would confirm it. It does not search the 26! keys exhaustively; a wrong guess is recovered from without starting
   over. (Brief, "What the system must do", "Quality targets")
4. **Ask:** the system draws on many kinds of knowledge about English: likely short words, letter frequency, vowels
   and consonants, likely and unlikely double letters, legal and illegal letter combinations, common prefixes and
   suffixes, words that fit a pattern of known and unknown letters, spelling, word structure and grammar.
   (Brief, "What the system must do")
5. **Ask:** the knowledge comes from domain experts, by recording the heuristics a person uses while solving a number
   of cryptograms. (Brief, "Users and outside systems")
6. **Context:** only simple (single) substitution ciphers: each ciphertext letter stands for exactly one plaintext
   letter and no two ciphertext letters stand for the same plaintext letter. Plaintext is English, over the 26
   uppercase letters. Other cipher types are out of scope. (Brief, "Constraints", "Out of scope")
7. **Context:** as an intelligent system it should never be actively dangerous. (Brief, "Quality targets")
8. **Open items:** no response-time, accuracy or capacity targets; no user interface or platform; behaviour when
   stuck beyond reporting it is not specified. (Brief, "Quality targets", "Out of scope or unknown")

## To check

- **Vague, possible:** "stop when the cryptogram is solved". Nothing says how the system knows it is solved (every
  letter assigned? every word a known English word?). Settles with: what counts as solved? → OPEN-008.
- **Vague, possible:** "every plaintext letter is replaced by a different letter" can be read as "no letter stands
  for itself", a common rule for published cryptograms, or only as "the mapping is one to one". Settles with: may a
  letter stand for itself? → OPEN-004.
- **Loose end, certain:** hints are "applied directly", but nothing says what happens if a hint contradicts another
  hint or the cipher's one-to-one rule. → OPEN-007.
- **Vague, possible:** "never actively dangerous" has no stated meaning for a program that only reads and writes
  text. → OPEN-006.
- **Assumed:** the domain experts who supply heuristics are named only as a kind of person. → OPEN-005.

## Follow-through

| Item | Kind | Filed as | Touches | Next | Done so far |
|---|---|---|---|---|---|
| 1 | Ask | [REQ-001](../requirements/cryptogram-solving.md#req-001-solve-a-cryptogram) | UC-001, UC-002 | build | capture, product-discover, product-plan, requirements, ontology, architecture, usecase 2026-12-25; build-plan proposed 2026-12-25, waiting for approval (product-market skipped: no web searches approved) |
| 2 | Ask | [REQ-002](../requirements/cryptogram-solving.md#req-002-apply-hints-given-with-the-cryptogram) | UC-001, UC-002 | build | capture, product-discover, product-plan, requirements, ontology, architecture, usecase 2026-12-25; build-plan proposed 2026-12-25, waiting for approval (product-market skipped: no web searches approved) |
| 3 | Ask | [REQ-003](../requirements/cryptogram-solving.md#req-003-solve-by-assumption-and-backtracking) | UC-001, UC-002 | build | capture, product-discover, product-plan, requirements, ontology, architecture, usecase 2026-12-25; build-plan proposed 2026-12-25, waiting for approval (product-market skipped: no web searches approved) |
| 4 | Ask | [REQ-004](../requirements/cryptogram-solving.md#req-004-use-knowledge-of-english) | UC-001, UC-002 | build | capture, product-discover, product-plan, requirements, ontology, architecture, usecase 2026-12-25; build-plan proposed 2026-12-25, waiting for approval (product-market skipped: no web searches approved) |
| 5 | Ask | [REQ-005](../requirements/cryptogram-solving.md#req-005-record-heuristics-from-expert-solvers) | UC-001, UC-002 | build | capture, product-discover, product-plan, requirements, ontology, architecture, usecase 2026-12-25; build-plan proposed 2026-12-25, waiting for approval (product-market skipped: no web searches approved) |
| 6, 7 | Context | [CTX-003 to CTX-006](../requirements/context.md) | nothing found | done | requirements 2026-12-25 |
| 8 | Open items | [OPEN-001 to OPEN-008](../project/open.md) | nothing found | decide | capture 2026-12-25 |
