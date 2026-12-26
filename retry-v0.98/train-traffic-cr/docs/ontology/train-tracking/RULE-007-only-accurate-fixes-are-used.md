---
id: RULE-007
name: Only accurate fixes are used
context: train-tracking
status: approved
statement: "A fix whose estimated position error exceeds 10 yards, or speed error 1.5 mph, is not used as the train's position."
applies_to: [PositionFix, TrackedTrain]
satisfies: [NFR-001, NFR-002]
enforced_in: []
proved_by: []
open_questions: []
---

# RULE-007: Only accurate fixes are used

Routing and collision avoidance must never act on a position worse than promised.
