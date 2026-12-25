---
id: RULE-002
name: A route is feasible before it is issued
context: planning
status: approved
statement: "A route is issued only when each section connects to the next, is in service, and is claimed by no other route in an overlapping time window."
applies_to: [TrainRoute, TrackSection]
satisfies: [FR-007, FR-009]
enforced_in: []
proved_by: []
open_questions: []
---

# RULE-002: A route is feasible before it is issued

A route is issued only when each section connects to the next, is in service, and is claimed by no other route in an overlapping time window. It serves FR-007, FR-009; without it, a train could be sent onto track that is closed, unconnected or already given to another train.
