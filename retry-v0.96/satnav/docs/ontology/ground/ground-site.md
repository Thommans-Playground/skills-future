---
name: GroundSite
context: ground
type: aggregate-root
status: draft
definition: "A place on the ground that holds system equipment (a control centre, a monitoring station or an uplink station) with its power supply."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "houses", to: GroundEquipment, from_count: "1", to_count: "1..*", kind: aggregation }
  - { verb: "is supplied by", to: PowerGrid, from_count: "0..*", to_count: "1" }
attributes:
  - { name: name, type: "text", required: true }
  - { name: kind, type: "control centre | monitoring | uplink", required: true }
  - { name: backupFuelHours, type: "hours", required: true }
sources: [FR-033, FR-034, FR-035, NFR-024]
life_out: [make, remove]
open_questions: []
---

# GroundSite

A place on the ground that holds system equipment (a control centre, a monitoring station or an uplink station) with its power supply.

Sites are built and closed by projects outside these use cases (life_out: make, remove, assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | A site's power state is decided for the whole site at once. |  | ground segment practice, general knowledge |

## Built as

Stored in table `gnd_ground_site` of the [ground data](../../architecture/data/ground.md); its hexagon is Ground in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/ground-site-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `OnPurchasedPower` | running on the purchased supply | no |
| `OnBackupPower` | running on its own generation | no |
| `Unpowered` | no power: its equipment is down | no |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| `OnPurchasedPower` | purchased power fails | system | RULE-015 | `OnBackupPower` | operator alerted | UC-010 step 3 |
| `OnBackupPower` | purchased power stable | system |  | `OnPurchasedPower` |  | UC-010 step 5 |
| `OnBackupPower` | backup fuel exhausted | system |  | `Unpowered` | operator alerted | UC-010 3b |
| `Unpowered` | power restored | system |  | `OnPurchasedPower` |  | UC-010 step 5 |
