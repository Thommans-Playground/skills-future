---
id: RULE-006
name: No assumption is made again on the same basis
context: solving
status: draft
statement: "The Reasoner never makes an assumption with the same substitution as one already retracted while the same assumptions it rested on are still in force."
applies_to: [Assumption, Reasoner]
satisfies: [NFR-002, FR-014, FR-003]
enforced_in: []
proved_by: []
open_questions: ["OPEN-010: the test set NFR-002 is checked against"]
---

# RULE-006: No assumption is made again on the same basis

Without it the solver could make and retract the same guess forever. With it, each basis offers finitely many guesses, so every solve ends (NFR-002) in a solution or a no-progress report (FR-003).
