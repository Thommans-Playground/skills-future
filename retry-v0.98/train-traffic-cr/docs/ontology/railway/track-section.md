---
name: TrackSection
context: railway
type: entity
aggregate: Region
status: approved
definition: "A length of track between two points that one train at a time may be given."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "leads to", to: TrackSection, from_count: "1", to_count: "1..*" }
attributes:
  - { name: sectionId, type: "id", required: true }
  - { name: length, type: "yards", required: true }
  - { name: status, type: "available | unavailable", required: true }
sources: [FR-002, FR-004, FR-006]
open_questions:
  - "OPEN-016: what makes a track section unavailable, and who reopens it"
---

# TrackSection

A length of track between two points that one train at a time may be given.

Rules: RULE-004.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | entity | Routes, reservations and positions all name it, and it changes state when it fails. | aggregate-root: it is only ever changed with its region's track layout | RailTopoModel (UIC IRS 30100), railML 3 infrastructure |
| Aggregate root | Region | It is saved with its Region. | | RailTopoModel (UIC IRS 30100), railML 3 infrastructure |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).

## Built as

Stored in table `rw_track_section` of the [railway data](../../architecture/data/railway.md); served by the [railway-service API](../../architecture/api/railway-service.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/track-section-states.puml) and each use case's own state diagram draw from it, and name the same states.

### States

| State | Means | Ends here? |
|---|---|---|
| `available` | trains may be routed over it | no |
| `unavailable` | no route may include it (RULE-004) | no |

### Moves

One row per allowed move. A move with no use case yet cites its requirement and is drawn dashed.

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | add to the layout | operator (assumed) |  | `available` |  | FR-006 |
| `available` | close | trackside equipment or a dispatcher (assumed) |  | `unavailable` | track-section.closed published | FR-006 |
| `unavailable` | reopen | a dispatcher (assumed) |  | `available` |  | FR-006 |

### Refused moves

Every move not listed above is refused. Each needs an acceptance criterion.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `unavailable` | include in a route | refuses: the section is left out and another route is drawn (RULE-004); the section stays unavailable | AC-003-03 |
