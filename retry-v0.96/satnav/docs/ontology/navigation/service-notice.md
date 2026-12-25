---
name: ServiceNotice
context: navigation
type: aggregate-root
status: draft
definition: "A notice to users that named satellites will be out of service for a stated period, and why."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "announces an outage of", to: Satellite, from_count: "0..*", to_count: "1..*" }
attributes:
  - { name: satellites, type: "list of Satellite id", required: true }
  - { name: outageStart, type: "time", required: true }
  - { name: outageEnd, type: "time", required: true }
  - { name: reason, type: "text", required: true }
  - { name: publishedAt, type: "time", required: true }
sources: [FR-009, FR-010, NFR-006]
open_questions: []
---

# ServiceNotice

A notice to users that named satellites will be out of service for a stated period, and why.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | A notice is published, changed and cancelled on its own; users read it by its number. | part of Manoeuvre: a notice may cover several satellites and outages that are not manoeuvres | notices to users of comparable systems, unverified |

## Built as

Stored in table `nav_service_notice` of the [navigation data](../../architecture/data/navigation.md); its hexagon is Navigation in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/service-notice-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Published` | users can read it; the outage is ahead or under way | no |
| `Cancelled` | the outage was called off | yes |
| `Expired` | the outage has ended | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | publish | supervisor or system | outage starts at least 48 hours later, NFR-006 | `Published` |  | UC-008 step 3 |
| `Published` | change | supervisor or system | the outage has not ended | `Published` | users see the new times | UC-008 3a |
| `Published` | cancel | supervisor or system |  | `Cancelled` |  | UC-008 3b |
| `Published` | outage ends | timer |  | `Expired` |  | UC-008 step 7 |

### Refused moves

Every move not listed above is refused.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Expired` | change | refuses: "This notice has expired; publish a new one" | AC-008-15 |
