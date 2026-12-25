---
uid: 01a2ac40-da8b-7ba8-ba66-2e751b283a98
type: architecture
updated: 2026-12-25
status: draft
---

# Interfaces

Every connection between parts of the system, and to the outside. Protocols are open until the Choices still open on
the [hexagons page](hexagons.md) are decided.

## From the field, the trains and outside

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I1 | Navstar GPS | tracking `gps-receiver` | GPS receiver interface (not chosen) | fixes | none: broadcast | yes: to `PositionFix` | position (FR-012) |
| I2 | wayside detector | tracking `detector-link` | existing protocol | detections | device key (NFR-017) | yes: to `PositionFix` | position (FR-012) |
| I3 | onboard computer | tracking, train-health `onboard-link` | existing protocol over radio | odometry, readings, acknowledgements | device key | yes: to `PositionFix`, `SensorReading` | FR-012, FR-031 |
| I4 | planning, protection, train-health `onboard-link` | onboard computer | existing protocol over radio | routes, orders, warnings, alarms, brake commands | signed by the service | yes | FR-008, FR-025 to FR-027, FR-032 |
| I5 | interlocking | network `interlocking-link` | existing protocol | occupancy, set confirmations | device key | yes | FR-011, FR-016 |
| I6 | planning `interlocking-link` | interlocking | existing protocol | set requests | signed | yes | FR-011 |
| I7 | neighbour system | interchange `neighbour-link` | agreed format (OPEN-008) | offers, answers | neighbour key | yes | FR-019 to FR-021 |
| I14 | payroll `bank-link` | the bank | the bank's format (OPEN-023) | payment instructions out, confirmations in | the bank's key, both ways | yes: to and from `PayRun` | FR-051, NFR-021 |

## Service to service

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I8 | every service | every subscriber | messaging (not chosen) | the ontology's events | service identity | no | events in the ontology's Events table |
| I9 | planning, protection, interchange | network | remote call | `network.Control`, `network.Sections` | service identity | no | region control, section state |
| I10 | train-health, interchange | planning | remote call | `planning.Routes` | service identity | no | routes ahead |
| I11 | every service | operations | remote call | `operations.Log`, heartbeats | service identity | no | the log, redundancy |
| I13 | payroll | tracking | remote call, 200 ms timeout, rate-limited | `tracking.Positions` | service identity | no | is a named train known (FR-045); never waited on (NFR-019) |

## People

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I12 | consoles | their services | not chosen | the driving ports' calls | the person's sign-in and role (access.md) | no | every console action |
| I15 | crew terminals, payroll console | payroll | not chosen | `payroll.Duty`, `payroll.Staff`, `payroll.PayRuns` | the person's sign-in and role (access.md) | no | FR-045 to FR-052; pay data encrypted in transit (NFR-021) |
