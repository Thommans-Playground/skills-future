---
name: OnboardComputer
context: railway
type: external-system
status: approved
definition: "The computer on board each train that receives routes and brake commands and sends position and onboard readings."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: []
sources: [FR-005, FR-014, FR-016]
open_questions: []
---

# OnboardComputer

The computer on board each train that receives routes and brake commands and sends position and onboard readings.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | external-system | We talk to it but do not build it (CTX-004). | — | ERTMS/ETCS movement authority and braking curves |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).
