---
uid: 01a2adcd-6826-742b-be9e-df7a34f809ea
type: architecture
updated: 2026-12-25
status: draft
---

# Design principles

## The constraint the design turns on

Users must never be led astray by a wrong position without being warned in time: the broadcast is checked
independently, and a bad satellite is flagged within the time to alarm (CTX-012 and REQ-008, NFR-001).

## Constraints that shape the design

| Constraint | In short | Kind | Answered by |
|---|---|---|---|
| CTX-004 | runs around the clock | external | P3 |
| CTX-006 | operators and maintainers are outside; the system serves them | functional | P4 |
| CTX-010, CTX-013 | international and service standards | regulatory | P5 |
| CTX-011 | off-the-shelf first | strategic | P5, NFR-013 |
| CTX-012 | transmissions comply with regulations | regulatory | P2 |
| CTX-015 | a central team, many subcontractors | strategic | P6 |

## Principles

| # | Principle | Means in practice | Answers | Held by |
|---|---|---|---|---|
| P1 | The checker is not the maker. | Integrity is its own hexagon with its own monitoring data; Navigation never checks its own message alone | CTX-012, NFR-008 | RULE-001, RULE-003, the Integrity hexagon |
| P2 | Nothing reaches a satellite unauthenticated or unrecorded. | the `SatelliteLink` and `Uplink` adapters sign; every command is recorded | NFR-016, NFR-017 | RULE-010, mechanisms command authentication and audit |
| P3 | Every critical function has a twin. | two centres, several uplink stations, backup power and links | CTX-004, NFR-008 | mechanism failover, RULE-011, RULE-013, RULE-015 |
| P4 | Automation does the routine; people decide the exceptions. | each automatic action has a manual mode and a named decision point | CTX-006, NFR-010 | RULE-009, mechanism alerting |
| P5 | Standard interfaces at every edge. | outside models stop at anti-corruption adapters; the signal is published in an interface control document | CTX-010, CTX-013 | NFR-012, the adapters in [hexagons](hexagons.md) |
| P6 | One hexagon, one subcontract. | hexagons talk only through declared ports | CTX-015 | [hexagons](hexagons.md) context map |
