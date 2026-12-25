---
id: RULE-002
name: Replace a message before it expires
context: navigation
status: draft
statement: "Each operational satellite broadcasts a navigation message whose validity has not ended."
applies_to: [NavigationMessage, Satellite]
satisfies: [FR-005, NFR-002]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-007: see docs/project/open.md"
---

# RULE-002: Replace a message before it expires

Each operational satellite broadcasts a navigation message whose validity has not ended. An expired message gives positions that drift beyond accuracy. The refresh period is a suggestion (OPEN-007).
