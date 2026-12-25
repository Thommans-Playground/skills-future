---
name: ConflictPredicted
context: protection
type: domain-event
status: approved
definition: "A loss of safe separation was predicted."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: conflictId, type: "id", required: true }
  - { name: trains, type: "ids", required: true }
  - { name: place, type: "section id", required: true }
sources: [FR-025]
open_questions: []
---

# ConflictPredicted

A loss of safe separation was predicted.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | The display and the record react to it. | a call | common practice |
