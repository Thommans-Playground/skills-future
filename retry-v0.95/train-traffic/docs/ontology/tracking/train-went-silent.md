---
name: TrainWentSilent
context: tracking
type: domain-event
status: approved
definition: "No position arrived for a train within its staleness limit."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: trainId, type: "id", required: true }
  - { name: lastPosition, type: "TrainPosition", required: true }
sources: [FR-029]
open_questions: []
---

# TrainWentSilent

No position arrived for a train within its staleness limit.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Protection must react at once. | a call | common practice |
