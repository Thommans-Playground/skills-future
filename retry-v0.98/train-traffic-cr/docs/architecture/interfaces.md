---
uid: 01a2aff2-8e30-75fb-8c5e-86b1fde7f8cd
type: architecture
updated: 2026-12-26
status: draft
---

# Interfaces

Every connection between parts of the system, and to the outside, grouped by zone. The protocols left `not chosen` wait
on the hexagons page's [Choices still open](hexagons.md#choices-still-open). Each operation's detail is on its
[API page](api/).

## Into the system: control room to edge

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I1 | dispatcher, planner or engineer's browser | gateway | HTTPS and WebSocket | JSON | the person, a token from the identity provider (not chosen) | no | every console input |
| I17 | payroll officer's browser, or a crew sign-on point (OPEN-020) | payroll gateway | HTTPS | JSON | the person, a token from payroll's own sign-in realm | no | sign-on and off, pay runs |

## Inside: layer to layer

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I2 | gateway | each service's `api/*` | HTTPS | JSON | the person's token, passed on and checked again | no | route to the service |
| I3 | each hexagon's core | its `store/postgres` | in process, then SQL | entity | none: one process; the service's database user | yes: a mapper per aggregate | keep and load |
| I18 | payroll gateway | `api/payroll` | HTTPS | JSON | the person's token, passed on and checked again | no | route to payroll only |

## Inside: service to service

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I4 | routing, train-tracking, collision-avoidance, train-health `railway/client` | `api/railway` | HTTPS | JSON | service credential | no | read the network, trains and systems |
| I5 | railway | broker, `track-section.closed` v1 | not chosen | event | a broker user per service | no | routing re-routes |
| I6 | routing | broker, `route.issued` v1 | not chosen | event | a broker user per service | no | the route ahead for four hexagons |
| I7 | train-tracking | broker, `position.determined` v1, `position.lost` v1 | not chosen | event | a broker user per service | no | positions for three hexagons |
| I8 | collision-avoidance | broker, `collision.threatened` v1, `collision.resolved` v1 | not chosen | event | a broker user per service | no | alerts in both regions |
| I9 | train-health | broker, `reading.out-of-range` v1, `failure.likely` v1 | not chosen | event | a broker user per service | no | alerts on train health |

## Out to the railway: internal to external

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I10 | `radio/train` (routing, collision-avoidance) | onboard computer | not chosen | the train's own (OPEN-006) | not chosen (OPEN-001) | yes: `radio/train` | routes, brake commands, driver alerts |
| I11 | onboard computer | `feeds/onboard` (train-health) | not chosen | the train's own | not chosen | yes: `feeds/onboard` | onboard readings |
| I12 | GPS receivers | `feeds/gps` (train-tracking) | not chosen | the receiver's own | not chosen | yes: `feeds/gps` | satellite readings |
| I13 | location sensors | `feeds/location-sensors` (train-tracking) | not chosen | the sensor's own | not chosen | yes: `feeds/location-sensors` | own location readings |
| I14 | `trackside/routes` (routing) | trackside equipment | not chosen | the equipment's own (OPEN-006) | not chosen | yes: `trackside/routes` | set the route along the track |
| I15 | trackside equipment | `trackside/fault-feed` (railway) | not chosen | the equipment's own | not chosen | yes: `trackside/fault-feed` | section failures |
| I16 | `boundary/neighbour` (routing), planned | neighbouring operator's system | not chosen | agreed with each neighbour (OPEN-005) | not chosen | yes | hand-over at the boundary (NFR-005) |

## Checks

- Every crossing to the railway and to neighbours will use an authenticated, encrypted link once chosen; until then
  each is open under OPEN-001 and OPEN-006.
- Every event row names the event as the ontology's Events table does, with its version.
- No connection joins payroll (I17, I18, its store) to the traffic zones, the broker or their stores (NFR-012, P6).

## Open questions

- OPEN-001: which standards the links must meet
- OPEN-005: the neighbours' interface
- OPEN-006: the existing equipment and its protocols
