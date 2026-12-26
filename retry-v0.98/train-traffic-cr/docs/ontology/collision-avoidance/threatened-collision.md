---
name: ThreatenedCollision
context: collision-avoidance
type: aggregate-root
status: approved
definition: "Two trains whose positions, speeds and routes would bring them closer than their safe separation."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "involves", to: TrackedTrain, from_count: "0..*", to_count: "2" }
  - { verb: "issues", to: BrakeCommand, from_count: "1", to_count: "0..2", kind: composition }
  - { verb: "receives", to: StopOrder, from_count: "1", to_count: "0..*", kind: composition }
attributes:
  - { name: trains, type: "two train numbers", required: true }
  - { name: detectedAt, type: "time", required: true }
  - { name: status, type: "detected | braking | resolved", required: true }
sources: [FR-012, FR-013, FR-014, FR-015]
open_questions:
  - "OPEN-004: which wins when the automatic braking and a person disagree"
life_out: [see]
---

# ThreatenedCollision

Two trains whose positions, speeds and routes would bring them closer than their safe separation.

Rules: RULE-010, RULE-011, RULE-012.

**Out of its life here:** see, because dispatchers see a threatened collision as its alert in UC-004; a list of collisions is out for now (assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Its alerts, brake commands and stop orders must agree with its state in one save. | no record, just commands: nobody could tell what was done and why | ERTMS/ETCS movement authority and braking curves (supervision and intervention) |
| Aggregate root | ThreatenedCollision | It is its own root: what must stay consistent is inside it. | | ERTMS/ETCS movement authority and braking curves (supervision and intervention) |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).

## Built as

Stored in table `ca_threatened_collision` of the [collision-avoidance data](../../architecture/data/collision-avoidance.md); served by the [collision-service API](../../architecture/api/collision-service.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/threatened-collision-states.puml) and each use case's own state diagram draw from it, and name the same states.

### States

| State | Means | Ends here? |
|---|---|---|
| `detected` | alerts raised; dispatchers may stop a train | no |
| `braking` | a brake command is in force for at least one train | no |
| `resolved` | the trains are apart, or stopped, beyond their safe separation | yes |

### Moves

One row per allowed move. A move with no use case yet cites its requirement and is drawn dashed.

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | separation breached | system | RULE-010 | `detected` | collision.threatened published; drivers alerted | UC-005 step 3 |
| `detected` | a train reaches its braking point | system |  | `braking` | brake command sent (RULE-011) | UC-005 step 4 |
| `detected` | separation restored | system, after a stop order or a new route |  | `resolved` | collision.resolved published | UC-005 4a |
| `braking` | separation restored or trains stopped | system |  | `resolved` | collision.resolved published; brake command released | UC-005 step 5 |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `braking` | cancel the brake command | refuses: "Automatic braking stays on until the collision is resolved."; the command stays | AC-005-08 |
