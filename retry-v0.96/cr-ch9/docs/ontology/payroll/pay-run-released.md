---
name: PayRunReleased
context: payroll
type: domain-event
status: draft
definition: "A payroll clerk released a pay run: its payments are to be sent to the bank and its payslips issued."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: payRunId, type: "PayRun id", required: true }
  - { name: period, type: "PayPeriod", required: true }
  - { name: releasedAt, type: "date-time", required: true }
sources: [FR-051]
open_questions: []
---

# PayRunReleased

A payroll clerk released a pay run: its payments are to be sent to the bank and its payslips issued.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | The bank sending and the payslips follow the release, and can be repeated safely by the run's ID. | a direct call inside the release: a bank outage would block the release | common practice |
