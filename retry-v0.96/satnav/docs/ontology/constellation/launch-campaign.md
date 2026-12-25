---
name: LaunchCampaign
context: constellation
type: aggregate-root
status: draft
definition: "The work of getting one satellite from storage into its slot, from the start of launch preparation, with its campaign clock and deadline."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "puts", to: Satellite, from_count: "0..*", to_count: "1" }
  - { verb: "fills", to: OrbitalSlot, from_count: "0..*", to_count: "1" }
  - { verb: "has", to: PreparationStep, from_count: "1", to_count: "1..*", kind: composition }
  - { verb: "is ordered by", to: LaunchProvider, from_count: "0..*", to_count: "1" }
attributes:
  - { name: satellite, type: "Satellite id", required: true }
  - { name: slot, type: "OrbitalSlot id", required: true }
  - { name: clockStartedAt, type: "time", required: true }
  - { name: deadline, type: "time", required: true }
  - { name: warningAt, type: "time", required: true }
  - { name: reason, type: "new | replacement", required: true }
  - { name: replaces, type: "Satellite id", required: false }
sources: [FR-011, FR-012, FR-013, FR-017, FR-022, NFR-019, NFR-020]
open_questions: []
---

# LaunchCampaign

The work of getting one satellite from storage into its slot, from the start of launch preparation, with its campaign clock and deadline.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | A campaign has its own clock and deadline, which the customer's 168-hour target is measured on. | states of Satellite: the clock, steps and deadline belong to the campaign, and a lost satellite's campaign must stay on record | launch campaign practice, general knowledge |

## Built as

Stored in table `con_launch_campaign` of the [constellation data](../../architecture/data/constellation.md); its hexagon is Constellation in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/launch-campaign-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Preparing` | the clock runs; the satellite is being prepared | no |
| `Launched` | lift-off happened; placing and checkout under way | no |
| `Completed` | the satellite is transmitting | yes |
| `Failed` | the satellite was lost | yes |
| `Aborted` | called off before launch | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | open | supervisor | RULE-005 | `Preparing` | clock started | UC-004 step 2 |
| `Preparing` | lift-off | launch provider | every preparation step done | `Launched` |  | UC-004 step 4 |
| `Launched` | satellite declared operational | supervisor |  | `Completed` | elapsed time recorded | UC-005 step 5 |
| `Launched` | satellite lost | launch provider or system |  | `Failed` |  | UC-004 5a |
| `Preparing` | abort | supervisor |  | `Aborted` | satellite back to Stored, slot Vacant | UC-004 3a |

### Refused moves

Every move not listed above is refused.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Completed` | abort | refuses: "The campaign is complete" | AC-004-15 |
