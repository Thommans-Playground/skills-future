---
name: Keypad
context: weather
type: external-system
status: approved
definition: "The keypad the watcher and the maintainer press."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: drives, to: KeypadMode, from_count: "1", to_count: "1" }
attributes: []
sources: [FR-008, FR-009, FR-010, FR-011]
open_questions: []
---

# Keypad

Its key presses come in as signals; their meaning comes from KeypadMode.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Bought hardware the station drives but does not own (CTX-009) | part of the model: its make would leak into the core | ports and adapters (hexagonal architecture) |
