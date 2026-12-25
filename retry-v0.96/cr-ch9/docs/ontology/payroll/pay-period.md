---
name: PayPeriod
context: payroll
type: value-object
status: draft
definition: "The two weeks a pay run covers, from its first day to its last, split into its two weeks for overtime."
aliases: []
not_to_be_confused_with:
  - { name: TrafficPlan, because: "a traffic plan's period is for trains, not pay" }
relations: []
attributes:
  - { name: firstDay, type: "date", required: true }
  - { name: lastDay, type: "date", required: true }
sources: [FR-050, CTX-014]
open_questions:
  - "OPEN-021: when the week starts"
---

# PayPeriod

The two weeks a pay run covers, from its first day to its last, split into its two weeks for overtime (RULE-016).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Two dates; equal when the dates are equal. | entity: nothing about it changes | common practice |
