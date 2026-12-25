---
name: IntegrityAlert
context: integrity
type: aggregate-root
status: draft
definition: "The record that one satellite's broadcast signal went beyond the integrity threshold, from the moment it is seen until a supervisor confirms the satellite can be used again."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "is raised for", to: Satellite, from_count: "0..*", to_count: "1" }
  - { verb: "is raised from", to: SignalObservation, from_count: "1", to_count: "1..*", kind: dependency }
  - { verb: "is judged against", to: IntegrityThreshold, from_count: "0..*", to_count: "1", kind: dependency }
attributes:
  - { name: satellite, type: "Satellite id", required: true }
  - { name: raisedAt, type: "time", required: true }
  - { name: observedError, type: "metres", required: true }
  - { name: threshold, type: "IntegrityThreshold", required: true }
  - { name: confirmedBy, type: "person", required: false }
sources: [FR-007, FR-008, NFR-001]
open_questions: []
---

# IntegrityAlert

The record that one satellite's broadcast signal went beyond the integrity threshold, from the moment it is seen until a supervisor confirms the satellite can be used again.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | An alert has a life (raised, broadcast, waiting for confirmation, cleared) and must be traceable for service guarantees. | a flag on Satellite: the history of each breach would be lost, and integrity must stay separate from the satellite's own control | ICAO GNSS integrity concepts (time to alarm, alert limit), unverified |

## Built as

Stored in table `int_integrity_alert` of the [integrity data](../../architecture/data/integrity.md); its hexagon is Integrity in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/integrity-alert-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Raised` | the breach is seen; the satellite is not yet marked unusable in the broadcast | no |
| `Broadcast` | the satellite is marked unusable in what users receive | no |
| `AwaitingConfirmation` | the signal is back within threshold; a supervisor must confirm | no |
| `Cleared` | a supervisor confirmed; the satellite is usable again | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | breach seen | system | error above threshold, RULE-003 | `Raised` | operator alerted | UC-003 step 2 |
| `Raised` | unusable flag broadcast | system | within the time to alarm, NFR-001 | `Broadcast` |  | UC-003 step 4 |
| `Broadcast` | signal back within threshold | system |  | `AwaitingConfirmation` | supervisor alerted | UC-003 step 6 |
| `AwaitingConfirmation` | breach seen again | system |  | `Broadcast` |  | UC-003 6a |
| `AwaitingConfirmation` | confirm | supervisor | RULE-004 | `Cleared` | satellite marked usable | UC-003 step 8 |

### Refused moves

Every move not listed above is refused.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Broadcast` | confirm | refuses: "The signal is still outside its threshold"; the alert stays Broadcast | AC-003-08 |
