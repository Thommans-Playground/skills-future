---
updated: 2026-12-25
cores: unknown
db_connections: unknown
busy_limit: 0.7
---

# Load

A prediction, not a measurement. Rests on CTX-001 (users add no load: the signal is broadcast), CTX-003 (about 30
satellites) and CTX-005 (about 20 monitoring stations). Every figure is assumed until the coverage area is decided
(OPEN-001); the rates come from NFR-004 and NFR-021 (OPEN-007). The work grows with satellites and stations, never
with users.

## Work at peak

Seconds are for one request. **Outside limit** is the most per second an outside service allows, or `-` if none.

| Work | Per second at peak | Processor seconds | Total seconds | Database seconds | Outside limit | Basis |
|---|---|---|---|---|---|---|
| Telemetry frame checked against limits (30 satellites, 1 a second) | 30 | 0.005 | 0.05 | 0.002 | - | assumed |
| Ranging measurement stored (20 stations, about 10 satellites each, 1 every 30 s) | 7 | 0.001 | 0.01 | 0.002 | - | assumed |
| Signal observation compared with the broadcast (20 stations, 10 satellites, 1 a second) | 200 | 0.001 | 0.01 | 0 | - | assumed |
| Orbit and clock determination, whole constellation (once per cycle, spread over the cycle) | 0.0001 | 600 | 900 | 10 | - | assumed |
| Alert raised and shown | 1 | 0.01 | 0.1 | 0.01 | - | assumed |

## Data growth

| Record | Added per day | Size each | Kept for | At the end |
|---|---|---|---|---|
| Telemetry frame | 2,592,000 (30 satellites, 1 a second) | 2 KB | life of the system, 15 years (NFR-017, assumed) | about 28 TB |
| Ranging measurement | 576,000 | 200 bytes | 15 years | about 630 GB |
| Navigation message | 240 (30 satellites, 8 a day) | 1 KB | 15 years | about 1.3 GB |
| Command and decision log entry | 10,000 | 500 bytes | 15 years (NFR-017) | about 27 GB |

## Result

| Work | Per second | In flight | Cores busy | Database busy |
|---|---|---|---|---|
| Telemetry frame checked against limits (30 satellites, 1 a second) | 30.00 | 1.50 | 0.15 | 0.06 |
| Ranging measurement stored (20 stations, about 10 satellites each, 1 every 30 s) | 7.00 | 0.07 | 0.01 | 0.01 |
| Signal observation compared with the broadcast (20 stations, 10 satellites, 1 a second) | 200.00 | 2.00 | 0.20 | 0.00 |
| Orbit and clock determination, whole constellation (once per cycle, spread over the cycle) | 0.00 | 0.09 | 0.06 | 0.00 |
| Alert raised and shown | 1.00 | 0.10 | 0.01 | 0.01 |

- **Processor:** 0.43 busy; needs 1 core(s) to stay under 70%
- **Database connections:** 0.08 busy

## To measure

- Constellation size and station count, once the coverage area is decided (OPEN-001).
- Telemetry frame size and rate, from the satellite's design.
- Orbit and clock determination time, from a prototype run (NFR-003).
- Cores and database connections: unknown until the ground computing is chosen.
