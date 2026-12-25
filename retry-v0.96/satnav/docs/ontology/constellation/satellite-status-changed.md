---
name: SatelliteStatusChanged
context: constellation
type: domain-event
status: draft
definition: "A satellite's state or control mode changed."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: satellite, type: "Satellite id", required: true }
  - { name: from, type: "state", required: true }
  - { name: to, type: "state", required: true }
  - { name: controlMode, type: "automatic | manual", required: true }
sources: [FR-016, FR-018, FR-027, FR-031]
open_questions: []
---

# SatelliteStatusChanged

A satellite's state or control mode changed.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Navigation and integrity need to know which satellites to serve and watch. |  |  |
