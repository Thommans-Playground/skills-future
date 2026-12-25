---
id: RULE-004
name: One controlling dispatcher per region
context: network
status: approved
statement: "Each region has exactly one controlling dispatcher at any time, and only that dispatcher may route, order or close track in it."
applies_to: [Region, TrainRoute, MovementOrder, TrackSection]
satisfies: [FR-022, FR-023]
enforced_in: []
proved_by: []
open_questions: []
---

# RULE-004: One controlling dispatcher per region

Each region has exactly one controlling dispatcher at any time, and only that dispatcher may route, order or close track in it. It serves FR-022, FR-023; without it, two dispatchers could give a train conflicting instructions.
