---
name: GroundFaultDetected
context: ground
type: domain-event
status: draft
definition: "A ground site lost purchased power, a link failed over, or equipment failed."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: site, type: "GroundSite id", required: true }
  - { name: kind, type: "power | link | equipment", required: true }
  - { name: detectedAt, type: "time", required: true }
sources: [FR-033, FR-036, FR-040]
open_questions: []
---

# GroundFaultDetected

A ground site lost purchased power, a link failed over, or equipment failed.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Operations raises an alert; navigation reroutes uploads after a link change. |  |  |
