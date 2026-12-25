---
id: RULE-002
name: Hints come first and are never retracted
context: solving
status: draft
statement: "Every hint is in the key before the first assumption is made, and no backtracking ever takes a hint out of the key."
applies_to: [Hint, Key]
satisfies: [FR-007, FR-009]
enforced_in: []
proved_by: []
open_questions: ["OPEN-007: what happens when hints clash; assumed: they are refused before solving starts"]
---

# RULE-002: Hints come first and are never retracted

Hints are what the person knows (REQ-002). Treating one as a retractable guess would let the solver overrule the person; a wrong hint therefore ends in a no-progress report, not a silent change.
