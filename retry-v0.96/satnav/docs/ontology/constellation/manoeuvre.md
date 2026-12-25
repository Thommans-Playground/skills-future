---
name: Manoeuvre
context: constellation
type: aggregate-root
status: draft
definition: "A planned firing of a satellite's thrusters to change its orbit: to reach its slot, to stay in it, or to leave for disposal."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "moves", to: Satellite, from_count: "0..*", to_count: "1" }
  - { verb: "is announced by", to: ServiceNotice, from_count: "0..1", to_count: "0..1" }
attributes:
  - { name: satellite, type: "Satellite id", required: true }
  - { name: purpose, type: "placement | station-keeping | disposal", required: true }
  - { name: burnAt, type: "time", required: true }
  - { name: deltaV, type: "m/s", required: true }
  - { name: window, type: "time range", required: true }
sources: [FR-014, FR-023, FR-024, FR-025]
open_questions: []
---

# Manoeuvre

A planned firing of a satellite's thrusters to change its orbit: to reach its slot, to stay in it, or to leave for disposal.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | A manoeuvre is planned, approved, run and checked over days; its plan is changed or cancelled on its own. |  | flight dynamics practice, general knowledge |

## Built as

Stored in table `con_manoeuvre` of the [constellation data](../../architecture/data/constellation.md); its hexagon is Constellation in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/manoeuvre-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Planned` | worked out; can be changed | no |
| `Approved` | approved by a supervisor | no |
| `Executing` | the burn is commanded | no |
| `Completed` | the burn is done and the new orbit known | yes |
| `Cancelled` | called off before the burn | yes |
| `Failed` | the burn did not happen as planned | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | plan | system | drift predicted, FR-023 | `Planned` |  | UC-008 step 2 |
| `Planned` | change | operator |  | `Planned` |  | UC-008 3a |
| `Planned` | approve | supervisor |  | `Approved` | notice published | UC-008 step 3 |
| `Approved` | command burn | system | RULE-008 | `Executing` | satellite Unusable | UC-008 step 4 |
| `Executing` | orbit confirmed | system |  | `Completed` |  | UC-008 step 6 |
| `Executing` | burn off nominal | system |  | `Failed` | anomaly raised | UC-008 6a |
| `Planned` | cancel | operator |  | `Cancelled` |  | UC-008 3b |
| `Approved` | cancel | supervisor |  | `Cancelled` | notice cancelled | UC-008 3b |

### Refused moves

Every move not listed above is refused.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Executing` | cancel | refuses: "The burn is under way" | AC-008-13 |
| `Planned` | approve by someone who is not a supervisor | refuses: "Your role cannot do this." | AC-008-08 |
