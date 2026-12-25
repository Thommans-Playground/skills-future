---
uid: 01a2adcd-6826-73f2-8a25-1c1573e95cf7
type: architecture
updated: 2026-12-25
status: draft
system: satnav
release: none yet
---

# Satellite navigation system: solution architecture

Satellites broadcast navigation signals that anyone with a receiver can use; a ground segment works out each
satellite's orbit and clock, uploads them, watches the broadcast, and keeps the satellites and itself in service.
Context: [system context](../requirements/context.md). Principles: [design principles](principles.md). Nothing is
agreed or built.

### Built and not built

| Part | Designed | Built | State | Why not further |
|---|---|---|---|---|
| Navigation, Integrity, Constellation, Ground, Operations hexagons | yes, draft | no | designed only | Plan stage |
| On-board navigation payload software | outline only | no | designed only | satellite design not started |

## Decisions at a glance

No decision records yet. Every technology choice is open: see Choices still open in [hexagons](hexagons.md).

## Logical view

### Tiers and zones

The internet zone of a web system has no counterpart here: users only receive the broadcast. The zones are:

| Field | Space | Ground stations | Control centres | External |
|---|---|---|---|---|
| **Purpose** | broadcast the signal; obey authenticated commands | measure, observe, uplink, relay telemetry | decide, compute, keep the records | services we buy |
| **Parts** | satellites with on-board payload and fault detection | monitoring stations, uplink stations, site agents | the five hexagons, the operator console, the store | launch provider, purchased power and communications, time laboratory, duty roster |
| **Does** | transmits; sets its own unusable flag on an on-board fault | forwards data; transmits uploads and commands | runs the use cases | as contracted |
| **Accepts from** | authenticated uplinks only (NFR-016) | control centres only | operators' consoles on the operations network; stations | — |
| **Calls** | nothing; broadcasts | control centres; satellites | stations; external through adapters only | — |
| **Boundary** | on-board authentication | station firewalls; encrypted links | no public address; signed-in consoles | adapters with timeouts and retries |

### Two flows that show how parts talk

| Flow | Kind | Path |
|---|---|---|
| upload cycle | request and reply | timer → Navigation → `MeasurementFeed` (Ground stations) → computation → `IndependentCheck` (Integrity) → `Uplink` (uplink station) → satellite |
| integrity alert | event | station → Integrity → `SetHealth` (Navigation) → uplink → satellite flag; `integrity.alert_raised` → Constellation (satellite Unusable), Operations (alert) |

### Domain

Contexts, concepts, events and the context map: [ontology](../ontology/README.md). Hexagons, ports, adapters and
shared mechanisms: [hexagons](hexagons.md).

## Process view

Three clocks drive the work, all at once: the upload cycle (every few hours, NFR-002), the measurement and observation
streams (every second to 30 seconds, NFR-004), and telemetry (every second per satellite, NFR-021). People's actions
(campaigns, manoeuvres, repairs, releases) run beside them. What each use case must not see half-done is answered on
its page. Every connection: [interfaces](interfaces.md).

## Development view

One repository per hexagon, so each subcontractor owns one (CTX-015), plus one for the interface control document and
one for the on-board software. Not chosen yet.

## Physical view

```mermaid
flowchart LR
  subgraph Space
    S["Satellites (about 30, CTX-003)"]
  end
  subgraph Stations["Ground stations"]
    MS["Monitoring stations (about 20)"]
    US["Uplink stations (about 5)"]
  end
  subgraph Centres["Control centres"]
    P["Prime centre: five services, store, consoles"]
    B["Standby centre: same, in step"]
  end
  S -- "signal" --> MS
  US -- "uploads, commands" --> S
  S -- "telemetry" --> US
  MS & US <--> P
  MS & US <--> B
  P -- "replication" --> B
```

### Technology

Not chosen; each row of Choices still open in [hexagons](hexagons.md) waits for a decision record. Off-the-shelf
first (NFR-013).

### Persistence

One data page per context: [navigation](data/navigation.md), [integrity](data/integrity.md),
[constellation](data/constellation.md), [ground](data/ground.md), [operations](data/operations.md). Endpoints and
errors for the operator console: [API](api/control-centre.md).

| Data group | Store, and why | Kept for | Trade-off accepted |
|---|---|---|---|
| satellite, campaign, anomaly and manoeuvre records | transactional store, replicated to the standby centre | life of the system | replication lag up to 5 minutes (NFR-018) |
| telemetry and measurements | time-series store | life of the system (load.md: about 28 TB) | cheaper storage, slower old reads |
| audit records | append-only store | life of the system (NFR-017) | never changed |

Consistency: one transaction per aggregate inside a hexagon; events between hexagons, at least once.

## Scenarios (+1)

The upload cycle and the integrity alert (their use cases are written next) exercise the time budgets and the
independent check.

## Quality attributes

| Attribute | NFR | Tactics used | Measured | Evidence | Met? |
|---|---|---|---|---|---|
| Availability | NFR-007, NFR-009 | twins for every critical function; standby centre | budget only | [hexagons](hexagons.md) Availability | not yet |
| Time to alarm | NFR-001 | immediate health upload; on-board detection | budget only | [hexagons](hexagons.md) Time budget | not yet |
| Security | NFR-016 | signed uplinks and commands | not yet | | not yet |

## Known limitations

| ID | Limitation | Impact | Why accepted | Way out | Revisit when |
|---|---|---|---|---|---|
| OPEN-011 | time to alarm needs a satellite in view of an uplink station | users could use a bad signal longer than 10 s | the station network is not designed yet | 1. size stations once coverage is known 2. consider satellite-to-satellite relay | coverage decided (OPEN-001) |
| OPEN-012 | the two centres share one software | a software fault could stop both | design not started | 1. diverse software for the critical path 2. rehearse takeover | first ADR on the store |

## Open questions

- OPEN-001: coverage area
- OPEN-011: time to alarm and uplink coverage
- OPEN-012: common software fault in both centres
