# Cryptogram solving

Lets a person hand the system a cryptogram, with any hints, and get back the English plaintext, solved by reasoning as
a skilled human solver would.

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-001 | The system shall accept a cryptogram as a string of ciphertext. | Must | Draft | REQ-001 |
| FR-002 | When the cryptogram is solved, the system shall return its plaintext. | Must | Draft | REQ-001 |
| FR-003 | If the system can make no further progress, then it shall stop and report that it cannot solve the cryptogram. | Must | Draft | REQ-001 |
| FR-004 | The system shall take the cryptogram as solved only when every ciphertext letter in it has a plaintext letter and every resulting word is an English word it knows (assumed, OPEN-008). | Must | Draft | REQ-001 |
| FR-005 | If the cryptogram holds no letter, then the system shall refuse it and say why. | Should | Draft | REQ-001 |
| FR-006 | Where hints are given with the cryptogram, the system shall accept each hint as a ciphertext letter and the plaintext letter it stands for. | Must | Draft | REQ-002 |
| FR-007 | The system shall apply every hint before it makes any assumption of its own. | Must | Draft | REQ-002 |
| FR-008 | If a hint clashes with another hint or with the one-to-one rule of the cipher, then the system shall refuse the hints and name the hints that clash (assumed, OPEN-007). | Must | Draft | REQ-002, CTX-003 |
| FR-009 | While backtracking, the system shall keep every hint in force. | Must | Draft | REQ-002 |
| FR-010 | The system shall make an assumption that one ciphertext letter stands for one plaintext letter, choosing the most promising one its knowledge of English suggests. | Must | Draft | REQ-003 |
| FR-011 | When an assumption is made, the system shall work out its consequences across the whole cryptogram. | Must | Draft | REQ-003 |
| FR-012 | The system shall keep a record of every assumption in force, with the assumptions each conclusion rests on. | Must | Draft | REQ-003 |
| FR-013 | If a contradiction is found, then the system shall retract the assumption at fault and everything that rests on it, and keep everything else. | Must | Draft | REQ-003, CTX-003 |
| FR-014 | If no promising assumption is left while some assumption is still in force, then the system shall retract the latest assumption and everything that rests on it, and try another. | Must | Draft | REQ-003 |
| FR-015 | The system shall record, with each assumption, the heuristic that suggested it. | Must | Draft | REQ-003, CTX-005 |
| FR-016 | Before adopting a hypothesis about a whole word, the system shall check the evidence in the cryptogram that would confirm it. | Should | Draft | REQ-003 |
| FR-017 | The system shall suggest assumptions from likely English words of one to four letters. | Must | Draft | REQ-004 |
| FR-018 | The system shall suggest candidate words for a cipher word from the English words that fit its pattern of known letters, unknown letters and repeated letters. | Must | Draft | REQ-004 |
| FR-019 | The system shall rank assumptions by English letter frequency and by which letters are vowels and which consonants. | Must | Draft | REQ-004 |
| FR-020 | The system shall judge an assumption by how likely the letter pairs it produces are in English, doubled letters included. | Should | Draft | REQ-004 |
| FR-021 | The system shall suggest assumptions from common English prefixes and suffixes. | Should | Draft | REQ-004 |
| FR-022 | The system shall treat a word that, under the assumptions in force, cannot become any English word it knows as a contradiction. | Must | Draft | REQ-004 |
| FR-023 | The system shall judge an assumption by whether the sentences it produces can be English grammar. | Should | Draft | REQ-004 |
| FR-024 | The system shall keep, with each heuristic, the source it was recorded from: an expert solver's session or the brief. | Should | Draft | REQ-005, CTX-009 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-001 | Reasoning, not exhaustive search | On every cryptogram of the test set (OPEN-010), the number of assumptions made in one solve stays at or below a limit agreed with the brief author before the test (unknown, OPEN-001) | count the assumptions in each solve's record during a test-set run | Must | Draft | REQ-003, CTX-005 |
| NFR-002 | Every solve ends | Every solve of the test set, and of strings of random letters, ends with a plaintext or a no-progress report | run the test set and random letter strings; every run returns | Must | Draft | REQ-001 |
| NFR-003 | Solves enough cryptograms | The share of the test set returned with the correct plaintext is at least a level agreed with the brief author before the test (unknown, OPEN-001, OPEN-011) | test-set run, comparing each result with its known plaintext | Should | Draft | REQ-001 |
| NFR-004 | A heuristic can be added alone | Adding, changing or removing one heuristic changes no part of the solver outside the heuristics | review the change that adds one heuristic from an expert session | Should | Draft | REQ-005 |

## Requests

### REQ-001: Solve a cryptogram

Asked by the brief author, 2026-12-25. From [the brief note](../notes/2026-12-25-cryptanalysis-brief.md), item 1.

> Given a cryptogram as a string, enciphered with a single simple substitution cipher, return the original English
> plaintext. Stop when it is solved, or report that no further progress can be made.

**Story:** As a person with a cryptogram to solve, I want to hand it to the system and get the plaintext back, so that
I learn what the message says without working it out by hand.

**Why:** in general cryptanalysis is intractable; the system is limited to the simple substitution case so that it can
be solved by reasoning.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| Spaces and punctuation in the ciphertext come back unchanged in the plaintext | us | adopted | AC-001-02 |
| A cryptogram in lower case is read as the same letters in upper case | us, unverified | adopted | AC-001-03 |
| Solving the same cryptogram again gives the same plaintext | us | adopted | AC-001-04 |
| The person wants to change a hint: they hand the cryptogram over again with the new hints | us | rejected: no behaviour of its own; it is UC-001 again | |

### REQ-002: Apply hints given with the cryptogram

Asked by the brief author, 2026-12-25. From [the brief note](../notes/2026-12-25-cryptanalysis-brief.md), item 2.

> Hints given with the cryptogram, such as "the letter C represents the plaintext letter O", are applied directly.

**Story:** As a person with a cryptogram to solve, I want to give the hints I already know with it, so that the system
starts from what I know and solves it sooner **(assumed)**.

### REQ-003: Solve by assumption and backtracking

Asked by the brief author, 2026-12-25. From [the brief note](../notes/2026-12-25-cryptanalysis-brief.md), item 3.

> Solve by trial and error as a skilled human solver does: make a promising assumption about a letter substitution
> and follow its consequences through the message; build further assumptions on earlier ones while each brings the
> solution closer; detect being stuck or a contradiction (such as a sentence that makes no sense) and backtrack,
> retracting the faulty assumption and everything based on it. Keep a record of the assumptions made so far, so their
> consequences can be worked out and they can be retracted. Reason from specific clues to a general conclusion, or from
> a hypothesis back to the evidence that would confirm it, as the situation suggests. Do not search the 26! (about
> 4.03 x 10^26) possible substitutions exhaustively; recover from a wrong guess without starting over.

**Story:** As a person with a cryptogram to solve, I want the system to guess, check and back out of wrong guesses as
I would, so that it reaches the plaintext in reasonable time where trying every key is hopeless.

**Why:** exhaustive search over 26! keys is "pretty much senseless"; wrong guesses are expected and must be
recoverable.

### REQ-004: Use knowledge of English

Asked by the brief author, 2026-12-25. From [the brief note](../notes/2026-12-25-cryptanalysis-brief.md), item 4.

> Draw on many kinds of knowledge about English: likely one- to four-letter words (a, I, it, in, is, of, or, on, the,
> one, our); letter frequency, vowels and consonants, common double letters (tt, ll, ss) and unlikely ones (qq); legal
> and illegal letter combinations (qu against zg); common prefixes and suffixes (re, anti, un; ly, ing, es, ed); words
> that fit a pattern of known and unknown letters (S?ALL); spelling, word structure and grammar (a sentence usually has
> a noun and a verb; "it is" is likelier than "if is").

**Story:** As a person with a cryptogram to solve, I want the system to use what a skilled solver knows about English,
so that its guesses are promising ones and nonsense is caught.

#### Examples

| Scenario | From | Verdict | Became |
|---|---|---|---|
| A one-letter cipher word is most likely A or I | brief | adopted | AC-001-16 |
| A pattern S?ALL with one unknown letter suggests SMALL or SHALL | brief | adopted | AC-001-17 |
| A guess that yields QQ or ZG is unlikely and points to a wrong assumption | brief | adopted | AC-001-19 |
| "It is" is likelier than "if is" | brief | adopted | AC-001-22 |

### REQ-005: Record heuristics from expert solvers

Asked by the brief author, 2026-12-25. From [the brief note](../notes/2026-12-25-cryptanalysis-brief.md), item 5.

> The knowledge comes from domain experts: record the heuristics a person uses while solving a number of cryptograms.

**Story:** As a domain expert who solves cryptograms **(assumed)**, I want the heuristics I use to be written down and
given to the system, so that it solves the way I do **(assumed)**.

## Out of scope

- Other cipher types: transposition, polyalphabetic and so on.
- Keeping cryptograms, hints or results between solves; a person changes a hint by handing the cryptogram over again
  (assumed).
- Sign-in or accounts: one person uses the solver on their own computer (CTX-001, assumed).

## Open questions

- OPEN-001: performance, accuracy and capacity targets
- OPEN-002: behaviour when stuck, beyond reporting it
- OPEN-003: user interface and platform
- OPEN-004: form of the ciphertext
- OPEN-005: who the domain experts are
- OPEN-006: meaning of "never actively dangerous"
- OPEN-007: contradictory hints
- OPEN-008: what counts as solved
- OPEN-010: a test set of cryptograms with known plaintexts
- OPEN-011: whether reasoning alone solves typical cryptograms

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | What counts as solved? | every letter assigned and every word a known English word | assumed: every letter assigned and every word a known English word → FR-004, OPEN-008 |
| 2026-12-25 | What happens when hints clash? | refuse them and name the clash | assumed: refuse them and name the clash → FR-008, OPEN-007 |
| 2026-12-25 | Can backtracking retract a hint? | no, a hint is a given fact | assumed: no, a hint is a given fact → FR-009 |
| 2026-12-25 | Are word breaks and punctuation kept in the ciphertext? | yes, only letters are enciphered | assumed: yes, only letters are enciphered → CTX-007, OPEN-004 |
| 2026-12-25 | May a letter stand for itself? | allowed, not ruled out | assumed: allowed, not ruled out → CTX-008, OPEN-004 |
| 2026-12-25 | When stuck, what beyond reporting it? | report it, nothing more | assumed: report it, nothing more → FR-003, OPEN-002 |
| 2026-12-25 | Who runs the solver: starts, stops, keeps logs, is told of failure? | the person using it, on their own computer; nothing kept | assumed: the person using it, on their own computer; nothing kept → CTX-002 |
| 2026-12-25 | Are cryptograms or results kept between solves, and can they be changed or removed? | no, each solve stands alone | assumed: no, each solve stands alone → left out: no record outlives a solve |
| 2026-12-25 | How long may a solve take, and how long may a cryptogram be? | unknown, ask the brief author | assumed: unknown → OPEN-001 |
| 2026-12-25 | Priorities as the product plan proposes? | yes | assumed: yes → FR-001 to FR-024, NFR-001 to NFR-004 |

## Dropped

| ID | What it said | Why dropped | Date |
|---|---|---|---|
