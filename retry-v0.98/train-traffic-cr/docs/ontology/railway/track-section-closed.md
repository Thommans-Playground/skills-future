---
name: TrackSectionClosed
context: railway
type: domain-event
status: approved
definition: "A track section has become unavailable."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: sectionId, type: "id", required: true }
  - { name: at, type: "time", required: true }
sources: [FR-006]
open_questions: []
---

# TrackSectionClosed

A track section has become unavailable.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Routing must react to it without the railway context knowing about routes. | — | VBench only |
