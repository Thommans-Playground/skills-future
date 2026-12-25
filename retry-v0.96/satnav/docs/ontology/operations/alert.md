---
name: Alert
context: operations
type: aggregate-root
status: draft
definition: "A call for a person's attention about an event the system cannot settle alone, from when it is raised until it is resolved."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "is assigned from", to: DutyRoster, from_count: "0..*", to_count: "1", kind: dependency }
attributes:
  - { name: source, type: "event name", required: true }
  - { name: severity, type: "warning | critical", required: true }
  - { name: raisedAt, type: "time", required: true }
  - { name: assignedTo, type: "person", required: true }
  - { name: acknowledgedBy, type: "person", required: false }
sources: [FR-017, FR-028, FR-029, FR-035, NFR-023]
open_questions: []
---

# Alert

A call for a person's attention about an event the system cannot settle alone, from when it is raised until it is resolved.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Each alert is acknowledged, escalated and resolved on its own, and its times prove NFR-023. |  | ITIL event management, unverified |

## Built as

Stored in table `ops_alert` of the [operations data](../../architecture/data/operations.md); its hexagon is Operations in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/alert-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Raised` | shown to the operator on duty | no |
| `Escalated` | not acknowledged in time; shown to the supervisor | no |
| `Acknowledged` | a person has taken it | no |
| `Resolved` | the cause is dealt with | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | event needs a person | system |  | `Raised` |  | UC-006 step 2 |
| `Raised` | acknowledge | operator |  | `Acknowledged` |  | UC-006 step 3 |
| `Raised` | time limit passes | timer | RULE-014 | `Escalated` |  | UC-006 3a |
| `Escalated` | acknowledge | supervisor |  | `Acknowledged` |  | UC-006 3a |
| `Acknowledged` | resolve | operator |  | `Resolved` |  | UC-006 step 8 |

### Refused moves

Every move not listed above is refused.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Resolved` | acknowledge | refuses: "Alert already resolved" | AC-006-15 |
