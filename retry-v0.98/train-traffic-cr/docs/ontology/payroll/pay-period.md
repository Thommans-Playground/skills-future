---
name: PayPeriod
context: payroll
type: value-object
status: draft
definition: "The fourteen days, two pay weeks, that one pay run pays for."
aliases: []
not_to_be_confused_with:
  - { name: TrafficPlan, because: "a traffic plan's planning period is for running trains; a pay period is for pay" }
relations: []
attributes:
  - { name: firstDay, type: "date", required: true }
  - { name: lastDay, type: "date, firstDay + 13", required: true }
sources: [FR-024, FR-025]
open_questions: ["OPEN-021: the day a pay week starts and the hour a day starts"]
---

# PayPeriod

The fourteen days, two pay weeks, that one pay run pays for. Each pay week is the week the 40-hour limit counts in
(RULE-016).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Two periods with the same first day are the same period. | entity: a period has no history of its own | HR Open Standards pay period, unverified |
