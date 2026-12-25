---
name: NavstarGps
context: tracking
type: external-system
status: approved
definition: "The satellite positioning service whose fixes the system uses but does not control."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "provides", to: PositionFix, from_count: "1", to_count: "0..*" }
attributes: []
sources: [FR-012, FR-013]
open_questions: []
---

# NavstarGps

The satellite positioning service whose fixes the system uses but does not control.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Outside the system; its fixes are lost in tunnels (CTX-003). |  | common practice |
