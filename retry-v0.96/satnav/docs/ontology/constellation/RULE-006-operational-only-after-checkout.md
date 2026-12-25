---
id: RULE-006
name: Operational only after checkout
context: constellation
status: draft
statement: "A satellite is declared operational only when every one of its checkout tests has passed."
applies_to: [Satellite, CheckoutTest]
satisfies: [FR-015, FR-016]
enforced_in: []
proved_by: []
open_questions: []
---

# RULE-006: Operational only after checkout

A satellite is declared operational only when every one of its checkout tests has passed. A satellite not checked out could broadcast a faulty signal.
