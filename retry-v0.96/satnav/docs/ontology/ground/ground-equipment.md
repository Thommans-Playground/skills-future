---
name: GroundEquipment
context: ground
type: aggregate-root
status: draft
definition: "A unit of ground equipment (a receiver, antenna, clock, computer or power unit) that can fail and be repaired, often with a redundant twin."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "is backed up by", to: GroundEquipment, from_count: "0..1", to_count: "0..1" }
attributes:
  - { name: site, type: "GroundSite id", required: true }
  - { name: kind, type: "text", required: true }
  - { name: redundantWith, type: "GroundEquipment id", required: false }
  - { name: software, type: "release version", required: false }
sources: [FR-040, FR-041, FR-042, NFR-008, NFR-027]
life_out: [make, remove]
open_questions: []
---

# GroundEquipment

A unit of ground equipment (a receiver, antenna, clock, computer or power unit) that can fail and be repaired, often with a redundant twin.

Equipment is installed and decommissioned by projects outside these use cases (life_out: make, remove, assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Each unit is taken out of service and returned on its own. | entity of GroundSite: a site's power and a unit's repair change at different times | asset management practice (ISO 55000), unverified |

## Built as

Stored in table `gnd_ground_equipment` of the [ground data](../../architecture/data/ground.md); its hexagon is Ground in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/ground-equipment-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `InService` | doing its job | no |
| `Standby` | ready to take over from its twin | no |
| `OutOfService` | taken out; its twin carries its function | no |
| `UnderRepair` | being repaired | no |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| `InService` | fault detected | system |  | `OutOfService` | twin takes over; work order opened | UC-012 step 2 |
| `InService` | take out of service | maintainer | RULE-011 | `OutOfService` | twin takes over | UC-012 step 2 |
| `Standby` | twin taken out | system |  | `InService` |  | UC-012 step 2 |
| `OutOfService` | start repair | maintainer |  | `UnderRepair` |  | UC-012 step 4 |
| `UnderRepair` | acceptance test passes | maintainer |  | `Standby` |  | UC-012 step 6 |
| `OutOfService` | work order cancelled: fault cleared or false | maintainer | a reason is given | `Standby` |  | UC-012 3a |

### Refused moves

Every move not listed above is refused.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `UnderRepair` | return with a failed test | refuses: "Acceptance test failed; the unit stays under repair" | AC-012-08 |
| `InService` | take out of service while its twin is not ready | refuses: "Its twin is not ready to take over" | AC-012-05 |
