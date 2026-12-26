---
id: RULE-001
name: No overlapping reservations
context: routing
status: approved
statement: "A track section is never reserved for two trains for overlapping times, in a route or in an active traffic plan."
applies_to: [SectionReservation, Route, TrafficPlan]
satisfies: [FR-002, FR-004, NFR-003]
enforced_in: []
proved_by: []
open_questions: []
---

# RULE-001: No overlapping reservations

Two trains given the same section at once is the collision the system exists to prevent.
