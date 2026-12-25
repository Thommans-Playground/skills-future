# Cryptogram solver (cryptanalysis): brief

Paraphrased from the chapter's opening (the inception material) and a few requirement-level facts from later sections; the book's analysis and design are left out.

## Vision
- Cryptanalysis is turning ciphertext back into plaintext; in general it is an intractable problem.
- We limit ourselves to the simple case: messages enciphered with a single substitution cipher, where every plaintext letter is replaced by a different letter.
- We want an intelligent system that solves such cryptograms automatically, in much the way a skilled human solver would.
- Overarching requirement: given a cryptogram, transform it back to its original plaintext, "assuming that only a simple substitution cipher was employed".

## What the system must do
- Accept a cryptogram (ciphertext) to be solved, supplied as a string.
- Accept optional hints given with the problem, such as "the letter C represents the plaintext letter O", and apply them directly.
- Produce the deciphered plaintext when it succeeds.
- Reason the way a human solver does:
  - make a promising assumption about a letter substitution and follow its consequences through the rest of the message;
  - build further assumptions on earlier ones while each brings the solution closer;
  - detect when it is stuck or has reached a contradiction (for example a sentence that makes no sense), and backtrack, undoing the faulty assumption and everything that was based on it.
- Draw on many different kinds of knowledge about English, for example:
  - likely one-, two-, three- and four-letter words (a, I, it, in, is, of, or, on, the, one, our);
  - letter frequency, vowels and consonants, common double letters (tt, ll, ss) and unlikely ones (qq);
  - legal and illegal letter combinations (qu versus zg);
  - common prefixes and suffixes (re, anti, un; ly, ing, es, ed);
  - words that fit a pattern of known and unknown letters (S?ALL);
  - spelling, word structure and grammar (a sentence usually has a noun and a verb; "it is" is likelier than "if is").
- Reason in either direction as the situation suggests: from specific clues to a general conclusion, and from a hypothesis back to the evidence that would confirm it.
- Keep a record of the assumptions made so far, so their consequences can be worked out and they can be retracted.
- Stop when the cryptogram is solved, or report that no further progress can be made.

## Users and outside systems
- A person who has a cryptogram to solve, and who may supply hints with it.
- The knowledge comes from domain experts: the chapter suggests recording the heuristics a person uses while solving a number of cryptograms.
- No other outside systems are named.

## Quality targets
- The plaintext alphabet is the 26 uppercase English letters, giving 26! (about 4.03 x 10^26) possible substitutions, so exhaustive search is "pretty much senseless"; the system must solve problems by reasoning, not brute force.
- Must cope with trial and error: wrong guesses are expected and must be recoverable without starting over.
- Like any intelligent system that may touch life or property, it should never be actively dangerous; such systems rarely have commonsense knowledge.
- No response-time, accuracy or capacity numbers are given.

## Constraints
- Only simple (single) substitution ciphers; each ciphertext letter stands for exactly one plaintext letter, and no two letters map to the same one.
- Plaintext is English.

## Out of scope or unknown
- Other cipher types (transposition, polyalphabetic and so on) are out of scope.
- The chapter gives no performance targets, user interface details, or platform requirements.
- How the system behaves when it is stuck, beyond reporting it, is not specified.
