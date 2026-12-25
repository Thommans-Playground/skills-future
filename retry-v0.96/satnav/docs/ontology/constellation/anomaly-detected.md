---
name: AnomalyDetected
context: constellation
type: domain-event
status: draft
definition: "A satellite's telemetry went outside its limits."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: satellite, type: "Satellite id", required: true }
  - { name: detectedAt, type: "time", required: true }
  - { name: parameter, type: "text", required: true }
sources: [FR-018]
open_questions: []
---

# AnomalyDetected

A satellite's telemetry went outside its limits.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Navigation and operations react to it. |  |  |
