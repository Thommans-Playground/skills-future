---
id: RULE-016
name: Release a slot only when its satellite has left
context: constellation
status: draft
statement: "An orbital slot is released only when its satellite is lost, failed or retired."
applies_to: [OrbitalSlot, Satellite]
satisfies: [FR-026]
enforced_in: []
proved_by: []
open_questions: []
---

# RULE-016: Release a slot only when its satellite has left

An orbital slot is released only when its satellite is lost, failed or retired. Releasing too early would let a second satellite be sent to a filled slot.
