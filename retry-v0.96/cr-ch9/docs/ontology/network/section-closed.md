---
name: SectionClosed
context: network
type: domain-event
status: approved
definition: "A track section was taken out of service."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: sectionId, type: "id", required: true }
  - { name: reason, type: "text", required: true }
  - { name: at, type: "date-time", required: true }
sources: [FR-017]
open_questions: []
---

# SectionClosed

A track section was taken out of service.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Planning and protection react to closed track without network calling them. | a call | common practice |
