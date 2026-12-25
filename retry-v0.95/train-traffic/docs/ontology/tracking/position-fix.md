---
name: PositionFix
context: tracking
type: value-object
status: approved
definition: "One raw position or distance from one source (GPS, odometry or a wayside detector), before fusion."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: source, type: "gps, odometry or detector", required: true }
  - { name: value, type: "location or distance", required: true }
  - { name: at, type: "date-time", required: true }
  - { name: accuracy, type: "yards", required: true }
sources: [FR-012]
open_questions: []
---

# PositionFix

One raw position or distance from one source (GPS, odometry or a wayside detector), before fusion.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A reading, not a thing with a life. | entity | common practice in sensor fusion |
