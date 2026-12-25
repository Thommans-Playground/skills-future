---
id: RULE-010
name: Only the Reasoner changes what is believed
context: solving
status: draft
statement: "A heuristic only suggests, draws a conclusion for the Reasoner to record, or reports a contradiction; only the Reasoner adds to or takes from the hints, assumptions and conclusions of a cryptogram."
applies_to: [Reasoner, Heuristic, Assumption, Conclusion]
satisfies: [FR-012, FR-015, NFR-004]
enforced_in: []
proved_by: []
open_questions: []
---

# RULE-010: Only the Reasoner changes what is believed

One place records every belief the same way, so the record of assumptions is complete (FR-012) and a heuristic can be added without touching the solving core (NFR-004).
