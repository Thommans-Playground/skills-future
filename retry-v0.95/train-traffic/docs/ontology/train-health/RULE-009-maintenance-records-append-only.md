---
id: RULE-009
name: Maintenance records are never changed
context: train-health
status: approved
statement: "A maintenance record is never changed or removed; a correction is a new record that names the record it corrects."
applies_to: [MaintenanceRecord]
satisfies: [FR-037]
enforced_in: []
proved_by: []
open_questions: []
---

# RULE-009: Maintenance records are never changed

A maintenance record is never changed or removed; a correction is a new record that names the record it corrects. It serves FR-037; without it, a unit's history could be rewritten, and predictions would start from a false condition.
