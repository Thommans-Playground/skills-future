---
name: BrakeCommand
context: collision-avoidance
type: value-object
status: approved
definition: "An order sent to a train's onboard computer to brake to a stop."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "sent to", to: OnboardComputer, from_count: "0..*", to_count: "1" }
attributes:
  - { name: train, type: "train number", required: true }
  - { name: at, type: "time", required: true }
sources: [FR-014]
open_questions: []
---

# BrakeCommand

An order sent to a train's onboard computer to brake to a stop.

Rules: RULE-011.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Defined by its train and time; kept within its collision. | — | ERTMS/ETCS movement authority and braking curves |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).

## Built as

Stored in table `ca_brake_command` of the [collision-avoidance data](../../architecture/data/collision-avoidance.md); served by the [collision-service API](../../architecture/api/collision-service.md).
