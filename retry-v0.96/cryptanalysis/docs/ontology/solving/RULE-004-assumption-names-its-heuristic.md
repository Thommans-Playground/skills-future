---
id: RULE-004
name: Every assumption names its heuristic
context: solving
status: draft
statement: "Every assumption in the record names the heuristic whose suggestion it was made on."
applies_to: [Assumption]
satisfies: [FR-015, NFR-001]
enforced_in: []
proved_by: []
open_questions: ["OPEN-010: the test set NFR-001 is checked against", "OPEN-011: whether reasoning alone solves typical cryptograms"]
---

# RULE-004: Every assumption names its heuristic

No assumption is made by blind enumeration: each has a reason a person could read. This is how reasoning, not exhaustive search, can be checked (NFR-001).
