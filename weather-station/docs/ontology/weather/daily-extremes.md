---
name: DailyExtremes
context: weather
type: aggregate-root
status: approved
definition: "The highest and lowest reading of one primary measurement over the previous 24 hours, with the time of each."
relations:
  - { verb: is built from, to: Reading, from_count: "1", to_count: "0..*" }
attributes:
  - { name: kind, type: primary measurement kind, required: true }
  - { name: high, type: Reading, required: false }
  - { name: low, type: Reading, required: false }
life_out: [make, remove]
sources: [FR-007, FR-009, FR-014]
open_questions:
  - "OPEN-006: rolling day or since midnight?"
---

# DailyExtremes

Keeps the readings it needs for a rolling day (RULE-001); kept through power loss (FR-014).

## Life

Made at start-up and fed by every reading (UC-001); never cleared by hand: readings age out after 24 hours (RULE-001). Agreed out by the user, 2026-12-25.
