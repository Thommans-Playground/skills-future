---
id: RULE-009
name: The plaintext keeps everything but letters
context: solving
status: draft
statement: "The plaintext has the same length as the ciphertext, and every character that is not a letter stands in the same place unchanged."
applies_to: [Plaintext, Ciphertext]
satisfies: [FR-002]
enforced_in: []
proved_by: []
open_questions: ["OPEN-004: form of the ciphertext"]
---

# RULE-009: The plaintext keeps everything but letters

Only letters are enciphered (CTX-007); word breaks and punctuation are how the person reads the result and how the heuristics find words.
