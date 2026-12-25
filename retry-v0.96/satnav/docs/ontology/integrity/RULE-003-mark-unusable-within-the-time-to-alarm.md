---
id: RULE-003
name: Mark unusable within the time to alarm
context: integrity
status: draft
statement: "A satellite whose signal error exceeds the integrity threshold is marked unusable in the broadcast within the time to alarm."
applies_to: [IntegrityAlert, IntegrityThreshold, Satellite]
satisfies: [FR-007, NFR-001]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-011: see docs/project/open.md"
---

# RULE-003: Mark unusable within the time to alarm

A satellite whose signal error exceeds the integrity threshold is marked unusable in the broadcast within the time to alarm. Users must not be led astray by a bad signal for longer than the time to alarm. Whether every satellite can be reached in time is OPEN-011.
