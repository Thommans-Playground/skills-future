---
name: WorkedHours
context: payroll
type: value-object
status: draft
definition: "A train crew member's hours on duty for one day or one week, split into normal hours and overtime hours."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: day, type: "date, or the week's first day", required: true }
  - { name: normal, type: "hours", required: true }
  - { name: overtime, type: "hours", required: true }
sources: [FR-047, RULE-016]
open_questions:
  - "OPEN-021: overtime detail"
---

# WorkedHours

A train crew member's hours on duty for one day or one week, split into normal hours and overtime hours, worked out from their duties by RULE-016.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Worked out again from the duties whenever asked; never edited. | entity: would let hours drift from the duties | common practice |
