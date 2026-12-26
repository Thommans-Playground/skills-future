---
name: ReadingOutOfRange
context: train-health
type: domain-event
status: approved
definition: "An onboard reading is outside its normal range."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: reading, type: "OnboardReading", required: true }
sources: [FR-017]
open_questions: []
---

# ReadingOutOfRange

An onboard reading is outside its normal range.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Monitoring alerts the dispatcher. | — | VBench only |
