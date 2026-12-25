---
name: Anomaly
context: constellation
type: aggregate-root
status: draft
definition: "A satellite's telemetry outside its limits, from detection until the satellite is recovered or declared failed."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "concerns", to: Satellite, from_count: "0..*", to_count: "1" }
  - { verb: "is seen in", to: Telemetry, from_count: "1", to_count: "1..*", kind: dependency }
attributes:
  - { name: satellite, type: "Satellite id", required: true }
  - { name: detectedAt, type: "time", required: true }
  - { name: parameter, type: "telemetry name", required: true }
  - { name: value, type: "number", required: true }
  - { name: limits, type: "range", required: true }
  - { name: diagnosis, type: "text", required: false }
sources: [FR-018, FR-019, FR-020, NFR-022]
open_questions: []
---

# Anomaly

A satellite's telemetry outside its limits, from detection until the satellite is recovered or declared failed.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | An anomaly is worked on over hours or days and must stay on record. | a flag on Satellite | spacecraft anomaly reporting practice, general knowledge |

## Built as

Stored in table `con_anomaly` of the [constellation data](../../architecture/data/constellation.md); its hexagon is Constellation in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/anomaly-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Detected` | seen; the satellite is marked unusable | no |
| `Recovering` | an operator is commanding a recovery | no |
| `Resolved` | the satellite is back in its limits and in use | yes |
| `Unrecoverable` | the satellite was declared failed | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | telemetry out of limits | system |  | `Detected` | satellite Unusable; operator alerted | UC-006 step 2 |
| `Detected` | start recovery | operator | satellite in manual mode, RULE-009 | `Recovering` |  | UC-006 step 5 |
| `Recovering` | telemetry back in limits | operator |  | `Resolved` | satellite Operational | UC-006 step 7 |
| `Detected` | declare failed | supervisor |  | `Unrecoverable` | satellite Failed | UC-006 6a |
| `Recovering` | declare failed | supervisor |  | `Unrecoverable` | satellite Failed | UC-006 6a |

### Refused moves

Every move not listed above is refused.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Resolved` | declare failed | refuses: "The anomaly is resolved; open a new one" | AC-006-14 |
