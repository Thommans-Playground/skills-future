---
id: RULE-001
name: The key is one to one
context: solving
status: draft
statement: "In the key, no ciphertext letter has two plaintext letters and no plaintext letter stands for two ciphertext letters."
applies_to: [Key, Hint, Assumption, Conclusion, Contradiction]
satisfies: [FR-008, FR-013]
enforced_in: []
proved_by: []
open_questions: ["OPEN-014: which assumption is at fault in a contradiction"]
---

# RULE-001: The key is one to one

The cipher is a simple substitution (CTX-003). A key that breaks this cannot be the cipher, so a hint that would break it is refused (FR-008) and an assumption or conclusion that would break it is a contradiction (FR-013). Whether a letter may stand for itself is not part of this rule (CTX-008).
