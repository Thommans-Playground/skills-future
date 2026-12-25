---
id: RULE-004
name: Return to use only when confirmed
context: integrity
status: draft
statement: "A satellite marked unusable after an integrity alert is marked usable only after its signal is back within threshold and a supervisor confirms."
applies_to: [IntegrityAlert, Satellite]
satisfies: [FR-008]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-005: see docs/project/open.md"
---

# RULE-004: Return to use only when confirmed

A satellite marked unusable after an integrity alert is marked usable only after its signal is back within threshold and a supervisor confirms. A signal that recovered once may fail again; a person confirms (OPEN-005).
