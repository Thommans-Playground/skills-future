---
name: WaysideDetector
context: tracking
type: external-system
status: approved
definition: "Existing track-side equipment that reports a train passing a known point."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "provides", to: PositionFix, from_count: "1", to_count: "0..*" }
attributes: []
sources: [FR-012]
open_questions: []
---

# WaysideDetector

Existing track-side equipment that reports a train passing a known point.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Existing equipment reused through an adapter (CTX-004, NFR-015). |  | ETCS balise (unverified) |
