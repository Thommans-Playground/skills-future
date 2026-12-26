---
id: RULE-008
name: Alerts go to the train's region
context: traffic-monitoring
status: approved
statement: "Every alert about a train goes to the dispatchers of the region the train is in when it is raised; a collision alert goes to both trains' regions."
applies_to: [Alert, Region]
satisfies: [FR-009, FR-011, FR-013, FR-017, FR-020]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-008: who the dispatchers are"
  - "OPEN-013: the tolerance for an off-plan alert"
---

# RULE-008: Alerts go to the train's region

The person who can act must be the one told.

- OPEN-008: who the dispatchers are
- OPEN-013: the tolerance for an off-plan alert
