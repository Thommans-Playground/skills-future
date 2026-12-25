---
name: LeavePeriod
context: leave
type: value-object
status: approved
definition: "The days a request covers: a first and a last date, each a whole day or a half day."
aliases: [dates]
relations: []
attributes:
  - { name: firstDay, type: date, required: true }
  - { name: lastDay, type: date, required: true }
  - { name: firstDayHalf, type: "none | afternoon", required: true }
  - { name: lastDayHalf, type: "none | morning", required: true }
sources: [FR-001, FR-008]
open_questions: []
---

# LeavePeriod

Two dates and the half-day marks. Which of those days count as working days for the site comes from the
LeavePolicy, so the same period can cost different days at different sites.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | It has no identity: two periods with the same dates are the same | an entity: nothing ever refers to a period on its own | common practice (a date range) |
| Aggregate root | LeaveRequest | It is part of one request | | |
