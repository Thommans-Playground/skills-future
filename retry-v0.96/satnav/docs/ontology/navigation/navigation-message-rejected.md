---
name: NavigationMessageRejected
context: navigation
type: domain-event
status: draft
definition: "A newly computed navigation message failed its independent check."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: satellite, type: "Satellite id", required: true }
  - { name: issueOfData, type: "integer", required: true }
  - { name: reason, type: "text", required: true }
sources: [FR-004]
open_questions: []
---

# NavigationMessageRejected

A newly computed navigation message failed its independent check.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Operations raises an alert from it. |  |  |
