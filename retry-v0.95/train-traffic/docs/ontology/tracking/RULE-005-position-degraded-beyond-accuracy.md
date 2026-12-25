---
id: RULE-005
name: A position worse than 10 yards is degraded
context: tracking
status: approved
statement: "A train position whose estimated accuracy is worse than 10 yards is marked degraded."
applies_to: [TrainPosition, Train]
satisfies: [FR-013, NFR-012]
enforced_in: []
proved_by: []
open_questions: ["OPEN-010: whether 10 yards is reachable"]
---

# RULE-005: A position worse than 10 yards is degraded

A train position whose estimated accuracy is worse than 10 yards is marked degraded. It serves FR-013, NFR-012; without it, a dispatcher or protection could trust a position that is not accurate enough.
