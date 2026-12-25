---
name: Conflict
context: protection
type: aggregate-root
status: approved
definition: "A predicted loss of safe separation between two trains within the look-ahead time, from first prediction until it clears."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "involves", to: Train, from_count: "0..*", to_count: "2" }
  - { verb: "is judged by", to: SafeSeparation, from_count: "1", to_count: "1" }
attributes: 
  - { name: conflictId, type: "id", required: true }
  - { name: trains, type: "two Train ids", required: true }
  - { name: place, type: "TrackSection id", required: true }
  - { name: predictedAt, type: "date-time", required: true }
  - { name: timeToBraking, type: "seconds", required: true }
  - { name: status, type: "state", required: true }
sources: [FR-024, FR-025, FR-026, FR-029, FR-030]
open_questions: []
---

# Conflict

A predicted loss of safe separation between two trains within the look-ahead time, from first prediction until it clears.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | A conflict is warned, acted on and cleared as one thing, apart from the trains it involves. | value-object: it has a life and is recorded | ETCS movement authority and supervision (unverified); common practice in train protection |
| Aggregate root | Conflict | Its warnings and the stop it caused change together. |  |  |

## Built as

Stored in table `prt_conflict` of the [protection data](../../architecture/data/protection.md); served by the [protection operations](../../architecture/api/protection.md), in the protection hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/conflict-states.puml) and each use case's own state diagram draw from it, and name the same states. Before the use cases exist, each move cites the requirement that asks for it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Warned` | predicted; the dispatcher and both engineers are warned | no |
| `Intervened` | braking had to start; the system commanded a stop | no |
| `Cleared` | the trains are no longer predicted to meet | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | predict | system | separation lost within look-ahead (RULE-007) | `Warned` | ConflictPredicted sent; warnings sent | UC-008 step 3 |
| `Warned` | braking point reached | system | no order removed it | `Intervened` | StopCommanded sent | UC-008 5a |
| `Warned` | clear | system | separation kept over the look-ahead | `Cleared` |  | UC-008 step 5 |
| `Intervened` | clear | system | separation kept over the look-ahead | `Cleared` | the stop stays until released (RULE-008) | UC-008 step 5 |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion, named once the use case is written.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Intervened` | automatic release | refuses: the system never releases a stop itself (RULE-008) | AC-008-08 |
