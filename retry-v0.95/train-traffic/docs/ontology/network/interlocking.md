---
name: Interlocking
context: network
type: external-system
status: approved
definition: "The existing wayside equipment that sets switches and signals safely and reports section occupancy; it stays the vital safety layer."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: interlockingId, type: "id", required: true }
sources: [FR-011, FR-016]
open_questions: 
  - "OPEN-003: what the system may command"
---

# Interlocking

The existing wayside equipment that sets switches and signals safely and reports section occupancy; it stays the vital safety layer.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Existing equipment the system asks, never controls directly (CTX-004). | an entity: its logic is not ours | EULYNX interlocking interfaces (unverified) |
