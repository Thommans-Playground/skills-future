---
name: NavigationMessage
context: navigation
type: aggregate-root
status: draft
definition: "The data one satellite broadcasts for a set period: its orbit and clock, the system time offset, its health, and when the data is valid."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "carries", to: OrbitClockSolution, from_count: "1", to_count: "1", kind: composition }
  - { verb: "carries", to: SystemTime, from_count: "1", to_count: "1", kind: composition }
  - { verb: "is computed from", to: RangingMeasurement, from_count: "1", to_count: "1..*", kind: dependency }
attributes:
  - { name: satellite, type: "Satellite id", required: true }
  - { name: issueOfData, type: "integer", required: true }
  - { name: validFrom, type: "time", required: true }
  - { name: validUntil, type: "time", required: true }
  - { name: orbitClock, type: "OrbitClockSolution", required: true }
  - { name: systemTime, type: "SystemTime", required: true }
  - { name: health, type: "usable | unusable", required: true }
sources: [FR-001, FR-003, FR-004, FR-005, FR-006, FR-007]
open_questions:
  - "OPEN-007: how long a message stays valid, and so how often it is uploaded"
---

# NavigationMessage

The data one satellite broadcasts for a set period: its orbit and clock, the system time offset, its health, and when the data is valid.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | A message has its own identity (satellite and issue of data) and a life: computed, checked, uploaded, broadcast, replaced. | value-object: two messages with the same content at different times are different uploads with different outcomes | GPS and Galileo interface control documents (navigation message with issue of data), unverified |
| Aggregate root | NavigationMessage | Its check result, upload and validity must change together in one save. |  |  |

## Built as

Stored in table `nav_navigation_message` of the [navigation data](../../architecture/data/navigation.md); its hexagon is Navigation in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/navigation-message-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Computed` | generated for the next upload, not yet checked | no |
| `Checked` | passed the independent check, ready to upload | no |
| `Rejected` | failed the check; never uploaded | yes |
| `Uploaded` | the satellite confirmed it holds the message | no |
| `Broadcasting` | the satellite is transmitting it | no |
| `Superseded` | replaced by a newer message | yes |
| `Expired` | its validity ended before a newer one replaced it | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | generate | system, each upload cycle | the satellite is in service | `Computed` |  | UC-002 step 4 |
| `Computed` | check passes | system | RULE-001 | `Checked` |  | UC-002 step 5 |
| `Computed` | check fails | system |  | `Rejected` | alert raised | UC-002 5a |
| `Checked` | upload confirmed | system | satellite in automatic mode, RULE-007 | `Uploaded` |  | UC-002 step 7 |
| `Uploaded` | switch-over time reached | satellite |  | `Broadcasting` | previous message Superseded | UC-001 step 2 |
| `Broadcasting` | newer message broadcast | satellite |  | `Superseded` |  | UC-001 step 2 |
| `Broadcasting` | validity ends | timer | no newer message uploaded | `Expired` | satellite marked unusable, alert raised | UC-001 3a |

### Refused moves

Every move not listed above is refused.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Rejected` | upload | refuses: "Message failed its check; it cannot be uploaded"; the message stays Rejected | AC-002-06 |
