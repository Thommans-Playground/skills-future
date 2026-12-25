---
id: RULE-007
name: Trains keep safe separation
context: protection
status: approved
statement: "A conflict exists when two trains are predicted to come closer than the following train's braking distance plus the margin within the look-ahead time; a stop is commanded when braking must start."
applies_to: [Conflict, SafeSeparation, MovementOrder]
satisfies: [FR-024, FR-026, NFR-005]
enforced_in: []
proved_by: []
open_questions: ["OPEN-001: the margin and look-ahead the standard sets"]
---

# RULE-007: Trains keep safe separation

A conflict exists when two trains are predicted to come closer than the following train's braking distance plus the margin within the look-ahead time; a stop is commanded when braking must start. It serves FR-024, FR-026, NFR-005; without it, two trains could close on each other faster than they can stop.
