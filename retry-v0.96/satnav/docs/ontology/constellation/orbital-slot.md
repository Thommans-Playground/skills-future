---
name: OrbitalSlot
context: constellation
type: aggregate-root
status: draft
definition: "A position in the constellation's design (an orbital plane and a place in it, with a tolerance box) that one satellite fills."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: plane, type: "plane id", required: true }
  - { name: position, type: "angle in plane", required: true }
  - { name: tolerance, type: "box in km", required: true }
sources: [FR-011, FR-023, FR-026, FR-027]
life_out: [make, remove]
open_questions:
  - "OPEN-001: the number of slots follows the coverage area"
---

# OrbitalSlot

A position in the constellation's design (an orbital plane and a place in it, with a tolerance box) that one satellite fills.

Slots are made and removed by the constellation's design, which waits for the coverage area (OPEN-001); no use case makes or removes one (life_out: make, remove, assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Slots exist before and after the satellites that fill them; they are reserved and released on their own. | an attribute of Satellite: a vacant slot could not be seen or reserved | constellation design practice, general knowledge |

## Built as

Stored in table `con_orbital_slot` of the [constellation data](../../architecture/data/constellation.md); its hexagon is Constellation in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/orbital-slot-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Vacant` | no satellite fills it or is on its way | no |
| `Reserved` | a campaign's satellite is on its way to it | no |
| `Occupied` | an operational or unusable satellite fills it | no |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| `Vacant` | campaign opened | supervisor | RULE-005 | `Reserved` |  | UC-004 step 2 |
| `Reserved` | satellite declared operational | supervisor |  | `Occupied` |  | UC-005 step 5 |
| `Reserved` | satellite lost | system | RULE-016 | `Vacant` |  | UC-004 5a |
| `Occupied` | satellite failed or retired | system | RULE-016 | `Vacant` |  | UC-007 step 2 |

### Refused moves

Every move not listed above is refused.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Occupied` | reserve for another campaign | refuses: "Slot is occupied" | AC-004-08 |
| `Occupied` | release while its satellite is still in it | refuses; the slot stays Occupied and retiring the satellite is proposed | AC-007-05 |
