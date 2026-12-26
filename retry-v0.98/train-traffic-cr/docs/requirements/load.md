---
updated: 2026-12-26
cores: unknown
db_connections: unknown
busy_limit: 0.7
---

# Load

A prediction, not a measurement. Rests on CTX-003, whose figures nobody has given: every rate below is **assumed**,
for one region, until the customer answers OPEN-007 and OPEN-003. The processor and database seconds are assumed from
experience.

## Work at peak

Seconds are for one request. **Outside limit** is the most per second an outside service allows, or `-` if none.

| Work | Per second at peak | Processor seconds | Total seconds | Database seconds | Outside limit | Basis |
|---|---|---|---|---|---|---|
| Position readings (200 trains, one a second) | 200 | 0.002 | 0.01 | 0.001 | - | assumed |
| Onboard readings (200 trains, 10 systems, one a second each) | 2000 | 0.0005 | 0.005 | 0.0005 | - | assumed |
| Collision checks (one per position reading) | 200 | 0.005 | 0.01 | 0 | - | assumed |
| Operator inputs (20 dispatchers, one every 10 s) | 2 | 0.02 | 0.2 | 0.01 | - | assumed |
| Crew signing on and off (2,500 crew, twice a day, half within one hour of the morning shift change) | 0.35 | 0.01 | 0.1 | 0.005 | - | CTX-014; the peak hour assumed |

## Data growth

| Record | Added per day | Size each | Kept for | At the end |
|---|---|---|---|---|
| Position readings | 17,280,000 (200 a second) | 100 bytes | unknown | 1.7 GB a day; total unknown until a keeping time is set |
| Onboard readings | 172,800,000 (2,000 a second) | 50 bytes | unknown | 8.6 GB a day; total unknown |
| Maintenance jobs | unknown | 2 KB | unknown | unknown |
| Work spells | about 2,500 | 200 bytes | unknown (payroll law: OPEN-022) | 0.5 MB a day |
| Pay lines | about 430 (6,000 every 14 days) | 1 KB | unknown (payroll law: OPEN-022) | 6 MB per pay run |

## Result

| Work | Per second | In flight | Cores busy | Database busy |
|---|---|---|---|---|
| Position readings (200 trains, one a second) | 200.00 | 2.00 | 0.40 | 0.20 |
| Onboard readings (200 trains, 10 systems, one a second each) | 2000.00 | 10.00 | 1.00 | 1.00 |
| Collision checks (one per position reading) | 200.00 | 2.00 | 1.00 | 0.00 |
| Operator inputs (20 dispatchers, one every 10 s) | 2.00 | 0.40 | 0.04 | 0.02 |
| Crew signing on and off (2,500 crew, twice a day, half within one hour of the morning shift change) | 0.35 | 0.03 | 0.00 | 0.00 |

- **Processor:** 2.44 busy; needs 4 core(s) to stay under 70%
- **Database connections:** 1.22 busy

## To measure

- Trains in a region, readings per train per second, and dispatchers per region: from the customer (OPEN-007, OPEN-003).
- Cores and database connections: once the hardware is chosen.
- How long readings are kept: from the customer and the standards (OPEN-001).
- Payroll runs apart (NFR-012) and is not added to the traffic services' cores; a pay run's own time is NFR-013. The
  peak hour of signing on and off is assumed (OPEN-020).
