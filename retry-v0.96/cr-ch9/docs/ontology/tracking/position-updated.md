---
name: PositionUpdated
context: tracking
type: domain-event
status: approved
definition: "A train's fused position changed."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: trainId, type: "id", required: true }
  - { name: position, type: "TrainPosition", required: true }
sources: [FR-012, FR-014]
open_questions: []
---

# PositionUpdated

A train's fused position changed.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Protection, the display and onboard prediction all follow positions without tracking knowing them. | a call | common practice |
