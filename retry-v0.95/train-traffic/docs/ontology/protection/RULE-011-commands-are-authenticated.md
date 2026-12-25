---
id: RULE-011
name: Every command is authenticated
context: protection
status: approved
statement: "A command to a train or a wayside device, or an exchange with a neighbour, that fails its authentication or integrity check is refused and logged."
applies_to: [MovementOrder, TrainRoute, TrainHandover]
satisfies: [NFR-017]
enforced_in: []
proved_by: []
open_questions: []
---

# RULE-011: Every command is authenticated

A command to a train or a wayside device, or an exchange with a neighbour, that fails its authentication or integrity check is refused and logged. It serves NFR-017; without it, a forged or altered command could move or stop a train.
