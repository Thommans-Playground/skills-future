---
name: Alert
context: traffic-monitoring
type: aggregate-root
status: approved
definition: "A warning shown to the dispatchers of a region that something about a train needs their attention."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "is about", to: Train, from_count: "0..*", to_count: "1" }
  - { verb: "goes to", to: Region, from_count: "0..*", to_count: "1" }
attributes:
  - { name: kind, type: "position lost | off plan | collision | out of range | likely failure", required: true }
  - { name: train, type: "train number", required: true }
  - { name: raisedAt, type: "time", required: true }
  - { name: status, type: "raised | cleared", required: true }
sources: [FR-009, FR-011, FR-013, FR-017, FR-020]
open_questions: []
life_out: [change]
---

# Alert

A warning shown to the dispatchers of a region that something about a train needs their attention.

Rules: RULE-008, RULE-009.

**Out of its life here:** change, because an alert is raised and cleared only by its cause (assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Each alert is raised and cleared on its own, and one place gives dispatchers every kind. | each context alerts on its own: dispatchers would watch five lists | VBench only |
| Aggregate root | Alert | It is its own root: what must stay consistent is inside it. | | VBench only |

## Built as

Stored in table `tm_alert` of the [traffic-monitoring data](../../architecture/data/traffic-monitoring.md); served by the [monitoring-service API](../../architecture/api/monitoring-service.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/alert-states.puml) and each use case's own state diagram draw from it, and name the same states.

### States

| State | Means | Ends here? |
|---|---|---|
| `raised` | shown to the region's dispatchers | no |
| `cleared` | its cause has gone | yes |

### Moves

One row per allowed move. A move with no use case yet cites its requirement and is drawn dashed.

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | a cause is reported | system |  | `raised` | shown to the dispatchers of the train's region (RULE-008) | UC-004 5a |
| `raised` | the cause ends | system |  | `cleared` |  | UC-004 5b |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| — | none a user can try: every move is made by the system | | |
