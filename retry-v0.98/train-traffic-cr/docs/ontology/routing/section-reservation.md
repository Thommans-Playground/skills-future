---
name: SectionReservation
context: routing
type: aggregate-root
status: approved
definition: "The times for which one track section is reserved, and for which train and route."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "reserves", to: TrackSection, from_count: "1", to_count: "1" }
  - { verb: "holds time for", to: Route, from_count: "0..*", to_count: "0..*" }
attributes:
  - { name: section, type: "section id", required: true }
  - { name: slots, type: "list of from, to, route", required: true }
sources: [FR-002, FR-004]
open_questions: []
---

# SectionReservation

The times for which one track section is reserved, and for which train and route.

Rules: RULE-001.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | No two trains may hold one section at once, and only a root per section can check that in one save (RULE-001). | reservations inside Route: two routes saved at once could both take the same section | ERTMS/ETCS movement authority and braking curves (route setting and locking) |
| Aggregate root | SectionReservation | It is its own root: what must stay consistent is inside it. | | ERTMS/ETCS movement authority and braking curves (route setting and locking) |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).

## Built as

Stored in table `ro_section_reservation` of the [routing data](../../architecture/data/routing.md); served by the [routing-service API](../../architecture/api/routing-service.md).
