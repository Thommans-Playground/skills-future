---
id: RULE-003
name: Retraction takes exactly what rests on it
context: solving
status: draft
statement: "When an assumption is retracted, every assumption and conclusion that rests on it, directly or through others, is retracted with it, and every other assumption, conclusion and hint stays in force."
applies_to: [Assumption, Conclusion, Key, Contradiction]
satisfies: [FR-012, FR-013, FR-014]
enforced_in: []
proved_by: []
open_questions: ["OPEN-014: which assumption is at fault in a contradiction; assumed: the latest one the contradiction rests on"]
---

# RULE-003: Retraction takes exactly what rests on it

This is what lets the solver recover from a wrong guess without starting over (REQ-003). Retracting too little leaves conclusions with no basis; retracting too much throws away good work.
