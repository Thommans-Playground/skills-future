---
name: IntegrityAlertRaised
context: integrity
type: domain-event
status: draft
definition: "A satellite's broadcast signal went beyond the integrity threshold."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: satellite, type: "Satellite id", required: true }
  - { name: raisedAt, type: "time", required: true }
  - { name: observedError, type: "metres", required: true }
sources: [FR-007]
open_questions: []
---

# IntegrityAlertRaised

A satellite's broadcast signal went beyond the integrity threshold.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Navigation, constellation and operations each react to it. |  |  |
