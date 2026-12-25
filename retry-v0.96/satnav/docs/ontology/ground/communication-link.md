---
name: CommunicationLink
context: ground
type: aggregate-root
status: draft
definition: "A connection the system needs (ground site to ground site, or uplink to satellite) with a primary and a backup path, own or purchased."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "uses", to: CommsProvider, from_count: "0..*", to_count: "0..1" }
attributes:
  - { name: from, type: "GroundSite id", required: true }
  - { name: to, type: "GroundSite id or Satellite id", required: true }
  - { name: primaryPath, type: "own | purchased", required: true }
  - { name: backupPath, type: "own | purchased", required: true }
sources: [FR-036, FR-037, NFR-025]
life_out: [make, remove]
open_questions: []
---

# CommunicationLink

A connection the system needs (ground site to ground site, or uplink to satellite) with a primary and a backup path, own or purchased.

Links are set up and closed by projects outside these use cases (life_out: make, remove, assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Each link fails over on its own. |  | network operations practice, general knowledge |

## Built as

Stored in table `gnd_communication_link` of the [ground data](../../architecture/data/ground.md); its hexagon is Ground in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/communication-link-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `OnPrimary` | traffic on the primary path | no |
| `OnBackup` | traffic on the backup path | no |
| `Down` | both paths failed | no |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| `OnPrimary` | primary path fails | system |  | `OnBackup` | operator alerted | UC-011 step 2 |
| `OnBackup` | primary restored and stable | system |  | `OnPrimary` |  | UC-011 step 4 |
| `OnBackup` | backup path fails | system |  | `Down` | operator alerted | UC-011 2a |
| `Down` | a path restored | system |  | `OnBackup` |  | UC-011 4b |
