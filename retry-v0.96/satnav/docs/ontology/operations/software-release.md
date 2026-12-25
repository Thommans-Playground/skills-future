---
name: SoftwareRelease
context: operations
type: aggregate-root
status: draft
definition: "A version of the software for one ground element or for a satellite's on-board computer, from receipt to installation or rollback."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "is installed on", to: GroundEquipment, from_count: "0..*", to_count: "0..*" }
  - { verb: "is uploaded to", to: Satellite, from_count: "0..*", to_count: "0..*" }
attributes:
  - { name: target, type: "GroundEquipment kind or Satellite", required: true }
  - { name: version, type: "text", required: true }
  - { name: signature, type: "code", required: true }
  - { name: testReport, type: "link", required: true }
  - { name: preparedBy, type: "person", required: true }
  - { name: approvedBy, type: "person", required: false }
  - { name: previous, type: "version", required: false }
sources: [FR-043, FR-044, FR-045, NFR-014, NFR-028]
open_questions: []
---

# SoftwareRelease

A version of the software for one ground element or for a satellite's on-board computer, from receipt to installation or rollback.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | A release moves through verification, approval and installation on its own and must be traceable. |  | ITIL release management; SLSA provenance, unverified |

## Built as

Stored in table `ops_software_release` of the [operations data](../../architecture/data/operations.md); its hexagon is Operations in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/software-release-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Received` | delivered, not yet verified | no |
| `Verified` | origin and tests checked | no |
| `Rejected` | failed verification | yes |
| `Approved` | a supervisor approved installation | no |
| `Installed` | running on its target | no |
| `RolledBack` | removed; the previous release restored | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | receive | maintainer |  | `Received` |  | UC-013 step 1 |
| `Received` | verify | system | signature and tests valid | `Verified` |  | UC-013 step 2 |
| `Received` | verify fails | system |  | `Rejected` |  | UC-013 2a |
| `Verified` | approve | supervisor | RULE-012 | `Approved` |  | UC-013 step 4 |
| `Approved` | install | system |  | `Installed` |  | UC-013 step 5 |
| `Installed` | post-installation check fails | system |  | `RolledBack` | previous release restored | UC-013 6a |

### Refused moves

Every move not listed above is refused.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Rejected` | approve | refuses: "The release failed verification" | AC-013-07 |
| `Verified` | approve own release | refuses: "You prepared this release; another supervisor must approve it" | AC-013-05 |
