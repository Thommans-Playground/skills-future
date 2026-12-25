---
id: RULE-005
name: Solved means fully keyed and all English
context: solving
status: draft
statement: "A cryptogram is solved only when every ciphertext letter in it has a plaintext letter in the key and every word of the resulting text is in the Lexicon."
applies_to: [Cryptogram, Key, Lexicon, CipherWord]
satisfies: [FR-002, FR-004]
enforced_in: []
proved_by: []
open_questions: ["OPEN-008: what counts as solved; assumed as stated", "OPEN-013: which words the Lexicon holds and whether names are in it"]
---

# RULE-005: Solved means fully keyed and all English

Without a test the solver cannot stop, or stops on nonsense. A message with a word missing from the Lexicon, such as a name, cannot pass this test as written: OPEN-013.
