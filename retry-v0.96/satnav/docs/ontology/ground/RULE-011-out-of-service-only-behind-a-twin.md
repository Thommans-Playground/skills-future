---
id: RULE-011
name: Out of service only behind a twin
context: ground
status: draft
statement: "A unit of ground equipment is taken out of service only after its function has moved to a redundant unit."
applies_to: [GroundEquipment]
satisfies: [FR-041, NFR-008]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-012: see docs/project/open.md"
---

# RULE-011: Out of service only behind a twin

A unit of ground equipment is taken out of service only after its function has moved to a redundant unit. Repair must not stop the service. Twins that share a software fault are not independent (OPEN-012).
