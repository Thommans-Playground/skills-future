---
id: RULE-008
name: Only the controller releases, and only when clear
context: protection
status: approved
statement: "An automatic stop or a manual order is released only by the region's controlling dispatcher, only when no conflict remains for the train, and never by the system itself."
applies_to: [MovementOrder, Conflict]
satisfies: [FR-028]
enforced_in: []
proved_by: []
open_questions: []
---

# RULE-008: Only the controller releases, and only when clear

An automatic stop or a manual order is released only by the region's controlling dispatcher, only when no conflict remains for the train, and never by the system itself. It serves FR-028; without it, a stopped train could be set moving again while the danger remains.
