---
name: ControlHandedOver
context: network
type: domain-event
status: approved
definition: "Control of a region moved to another dispatcher."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: regionId, type: "id", required: true }
  - { name: from, type: "dispatcher id", required: true }
  - { name: to, type: "dispatcher id", required: true }
  - { name: at, type: "date-time", required: true }
sources: [FR-022]
open_questions: []
---

# ControlHandedOver

Control of a region moved to another dispatcher.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Displays and alerts follow the new controller without network calling them. | a call | common practice |
