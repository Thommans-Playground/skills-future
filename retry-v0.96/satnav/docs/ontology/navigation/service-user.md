---
name: ServiceUser
context: navigation
type: external-system
status: draft
definition: "Anyone using a receiver to get their position from the broadcast, military or civilian, on land, at sea or in the air."
aliases: [user, receiver]
not_to_be_confused_with: []
relations:
  - { verb: "receives", to: NavigationMessage, from_count: "0..*", to_count: "0..*" }
  - { verb: "reads", to: ServiceNotice, from_count: "0..*", to_count: "0..*" }
attributes: []
sources: [FR-001, FR-009]
open_questions: []
---

# ServiceUser

Anyone using a receiver to get their position from the broadcast, military or civilian, on land, at sea or in the air.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | Users and their receivers are outside the system (CTX-001). |  |  |
