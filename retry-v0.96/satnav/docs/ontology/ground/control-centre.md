---
name: ControlCentre
context: ground
type: aggregate-root
status: draft
definition: "A ground site from which operators control the satellites and ground sites; one is prime and the other stands by."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "is located at", to: GroundSite, from_count: "0..1", to_count: "1" }
attributes:
  - { name: site, type: "GroundSite id", required: true }
  - { name: dataInStepUntil, type: "time", required: true }
sources: [FR-038, FR-039, NFR-018, NFR-026]
life_out: [make, remove]
open_questions: []
---

# ControlCentre

A ground site from which operators control the satellites and ground sites; one is prime and the other stands by.

Control centres are built outside these use cases (life_out: make, remove, assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Which centre holds control is one decision for the whole system (RULE-013). |  | ground segment practice, general knowledge |

## Built as

Stored in table `gnd_control_centre` of the [ground data](../../architecture/data/ground.md); its hexagon is Ground in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/control-centre-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Prime` | holds control | no |
| `Standby` | in step with the prime, ready to take over | no |
| `TakingOver` | a takeover is under way | no |
| `Lost` | out of action | no |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| `Prime` | centre lost | system |  | `Lost` | standby alerted | UC-014 step 2 |
| `Standby` | start takeover | supervisor | RULE-013 | `TakingOver` |  | UC-014 step 3 |
| `TakingOver` | control confirmed | system |  | `Prime` |  | UC-014 step 6 |
| `Lost` | restored and in step | system |  | `Standby` |  | UC-014 6b |

### Refused moves

Every move not listed above is refused.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Standby` | start takeover while the other centre holds control | refuses: "The other centre still holds control" | AC-014-07 |
