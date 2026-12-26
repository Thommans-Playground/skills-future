---
uid: 01a2aff2-8e31-743c-af17-4512bde55a47
type: architecture
updated: 2026-12-26
status: draft
---

# Design principles

The few rules this system's design keeps. Each rules out a family of designs.

## The constraint the design turns on

Trains must never be given the same track or left unprotected because the system failed (NFR-003, NFR-008): a safety
function that one fault can stop makes the product worthless. It runs on many computers over a wide area (CTX-001).

## Constraints that shape the design

| Constraint | In short | Kind | Answered by |
|---|---|---|---|
| CTX-001 | many cooperating computers over a wide area | external | P2, P4 |
| CTX-005 | national and industry standards (OPEN-001) | regulatory | P1 |
| CTX-006 | off-the-shelf hardware and software first | strategic | P5 |
| CTX-007 | existing standards for communications, graphics, networking, sensors | strategic | P5, P3 |
| CTX-008 | requirements and hardware will change | strategic | P3 |
| CTX-013 | payroll in service within 18 months | external | P6 |

## Principles

| # | Principle | Means in practice | Answers | Held by |
|---|---|---|---|---|
| P1 | Safety lives in one small hexagon. | collision-avoidance alone decides threatened collisions and brakes; nothing else can cancel a brake | CTX-005, NFR-003 | RULE-011, the hexagons page |
| P2 | No single failure stops a capability. | every service and store runs as a pair in two sites; the broker as three | NFR-008 | the Availability table; the redundancy choice is still open |
| P3 | Outside formats stop at the adapter. | a sensor, radio or equipment format never reaches a core; a hardware change is an adapter change | CTX-008, NFR-010 | the anti-corruption adapters; a layer rule once code exists |
| P4 | Hexagons share events, not tables. | each owns its tables; others learn by event or ask through a port | CTX-001 | the data pages' rule D3 |
| P5 | Buy before build. | a standard product for broker, store, identity and radio, chosen by ADR; for payroll, perhaps the pay calculation itself (OPEN-028) | CTX-006, CTX-007 | the ADRs still to write (Choices still open) |
| P6 | Payroll stands apart from traffic. | payroll has its own zone, store, gateway and sign-in realm; no event, call, table or computer joins it to a traffic hexagon, so it can fail, slow down or go live on its own | NFR-012, CTX-013 | the hexagons page (separate ways, no port between them); the interfaces page (no crossing); fault-injection tests once built |

- P2, P3, P5 and P6 have nothing enforcing them yet beyond these pages: each waits for its ADR or for code.

## Open questions

- OPEN-001: which standards apply
