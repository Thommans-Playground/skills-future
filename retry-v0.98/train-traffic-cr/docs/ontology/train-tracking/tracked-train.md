---
name: TrackedTrain
context: train-tracking
type: aggregate-root
status: approved
definition: "A train as tracking knows it: its latest position and speed and whether it is tracked, degraded or lost."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "tracks", to: Train, from_count: "0..1", to_count: "1" }
  - { verb: "has latest", to: PositionFix, from_count: "1", to_count: "0..1" }
attributes:
  - { name: train, type: "train number", required: true }
  - { name: status, type: "tracked | degraded | lost", required: true }
  - { name: reportingInterval, type: "seconds", required: true }
sources: [FR-007, FR-008, FR-009, FR-010]
open_questions:
  - "OPEN-003: the reporting interval and the oldest a position may be"
life_out: [remove]
---

# TrackedTrain

A train as tracking knows it: its latest position and speed and whether it is tracked, degraded or lost.

Rules: RULE-005, RULE-006, RULE-007, RULE-012.

**Out of its life here:** remove, because a train stops being tracked when it leaves the network, which no requirement asks for yet (assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | It changes state on every fix and must be consistent with its latest fix. | a field on Train: tracking changes many times a second, the fleet list does not | TAF/TAP TSI train running information |
| Aggregate root | TrackedTrain | It is its own root: what must stay consistent is inside it. | | TAF/TAP TSI train running information |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).

## Built as

Stored in table `tt_tracked_train` of the [train-tracking data](../../architecture/data/train-tracking.md); served by the [tracking-service API](../../architecture/api/tracking-service.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/tracked-train-states.puml) and each use case's own state diagram draw from it, and name the same states.

### States

| State | Means | Ends here? |
|---|---|---|
| `tracked` | its latest fix used GPS and its own sensors | no |
| `degraded` | its latest fix used its own sensors alone | no |
| `lost` | no fix within its reporting interval | no |

### Moves

One row per allowed move. A move with no use case yet cites its requirement and is drawn dashed.

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | first fix with GPS | system |  | `tracked` | position.determined published | UC-001 step 4 |
| `tracked` | fix without GPS | system |  | `degraded` | position.determined published | UC-001 4a |
| `degraded` | fix with GPS | system |  | `tracked` | position.determined published | UC-001 4b |
| `tracked` | interval passes with no fix | timer |  | `lost` | position.lost published | UC-001 *a |
| `degraded` | interval passes with no fix | timer |  | `lost` | position.lost published | UC-001 *a |
| `lost` | fix arrives | system |  | `tracked` | position.determined published | UC-001 4b |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| — | none a user can try: every move is made by the system | | |
