---
uid: 01a2aff2-8e31-70d0-8031-0af61a4c7ff2
type: architecture
updated: 2026-12-26
status: draft
system: Train traffic management system
release: none yet
---

# Train traffic management system: solution architecture

Six traffic hexagons, each its own redundant service, joined by events, with a dispatcher console in front and the
railway's own equipment behind anti-corruption adapters. Beside them, and sharing nothing with them, a payroll hexagon
in its own zone with its own console and gateway (P6, NFR-012, [CR-001](../changes/CR-001-payroll.md)). Nothing is
built; nothing is agreed.

## Context and scope

Plan, route, track and protect a railway's trains and watch their onboard systems; apart from that, pay the
operator's staff. Context:
[system context](../requirements/context.md). Principles: [design principles](principles.md).
Diagrams: [system context](diagrams/system-context.puml), [containers](diagrams/containers.puml),
[deployment](diagrams/deployment.puml).

### Built and not built

| Part | Designed | Built | State | Why not further |
|---|---|---|---|---|
| all six services and the console | yes, to the hexagons | no | designed only | requirements and use cases are drafts |
| adapters to trains, sensors, trackside and neighbours | ports only | no | designed only | technology waits for OPEN-001, OPEN-002, OPEN-005, OPEN-006 |
| payroll service, its console and gateway | yes, to the payroll hexagon | no | designed only | requirements and use cases are drafts; build or buy waits for OPEN-028 |

## Decisions at a glance

None recorded yet. Each choice still open is listed on the [hexagons page](hexagons.md#choices-still-open), each
waiting for `/vbench:adr`.

## Logical view

### Tiers and zones

| Field | Edge | Internal | Data | External | Payroll (apart) |
|---|---|---|---|---|---|
| **Purpose** | let control-room consoles in | run the six hexagons | keep their data and carry events | trains, sensors, trackside equipment, GPS, neighbours | pay the staff |
| **Parts** | gateway, console's static files | the six services, two instances each | Postgres per service, the broker | onboard computers, receivers, equipment | payroll gateway and console, payroll-service, its own Postgres |
| **Does** | sign-in check, routing to services | the rules | storage, event delivery | readings in, commands out | sign-on and off, pay runs |
| **Accepts from** | control-room network only | the edge; the feed adapters | the internal zone only | the feed and link adapters only | the office network and crew sign-on points only |
| **Calls** | internal | data; external through adapters | nothing | the feed adapters | its own store only |
| **Boundary** | TLS ends at the gateway | each token checked again | no address outside the internal zone | per the link chosen (OPEN-006) | no route to or from the traffic zones, broker or stores (NFR-012) |

### Two flows that show how parts talk

| Flow | Kind | Path |
|---|---|---|
| a dispatcher approves a route | request and reply | console → gateway → routing-service → store; reply → console |
| a threatened collision | event | tracking-service publishes `position.determined` → collision-service → `collision.threatened` → monitoring-service → console; collision-service → radio → train |
| a payroll officer runs payroll | request and reply | payroll console → payroll gateway → payroll-service → its store; reply → payroll console; nothing crosses to traffic |

### Domain

Contexts, concepts, events and the context map: [ontology](../ontology/README.md). Hexagons:
[hexagons](hexagons.md).

## Process view

Always running: the sensor and onboard feeds, the reporting-interval timer in train-tracking, the failure predictor in
train-health, and event consumers in every traffic hexagon. Payroll runs only when a person asks: a sign-on, a sign-off
or a pay run. Every connection: [interfaces](interfaces.md).

## Development view

One repository per service with a meta-repo is likely, given subcontracted teams (CTX-009), but nothing is chosen:
see VBench's repository layout guidance; a decision for `/vbench:adr`.

## Physical view

Two control sites at least, each holding one instance of every traffic service and store, and the broker spread over
three nodes (P2). Payroll runs on computers of its own, a pair for NFR-008, with no network route to the traffic
computers (P6); whether on separate machines or separate instances is still open (hexagons page, OPEN-026). The [deployment diagram](diagrams/deployment.puml) draws it.

### Technology

| Layer | Product and version | Why this one |
|---|---|---|
| Runtime and framework | FastAPI (stack default) | not chosen by ADR |
| Front end | Next.js, Tailwind, TypeScript (stack default) | not chosen by ADR |
| Data | Postgres (stack default) | not chosen by ADR |
| Messaging | not chosen | Choices still open |
| Ingress and TLS | not chosen | |
| Observability | not chosen | |
| CI and CD | not chosen | |

### Persistence

One data page per context: [railway](data/railway.md), [routing](data/routing.md),
[train-tracking](data/train-tracking.md), [traffic-monitoring](data/traffic-monitoring.md),
[collision-avoidance](data/collision-avoidance.md), [train-health](data/train-health.md), [payroll](data/payroll.md).
How long anything is kept: OPEN-014; for pay records, payroll law (OPEN-022).

## Scenarios (+1)

Route a train and avoid a collision exercise the hard parts: the reservation rule and the safety path with its 1 s
budget. Their use case pages are written next.

## Quality attributes

| Attribute | NFR | Tactics used | Measured | Evidence | Met? |
|---|---|---|---|---|---|
| Performance | NFR-009, NFR-011 | read model; partition; cache | not yet | none | not yet |
| Availability | NFR-007, NFR-008 | two instances, two sites; three broker nodes | not yet | none | not yet |
| Safety | NFR-003 | one safety hexagon; worst-case lost train (RULE-012) | not yet | none | not yet |
| Accuracy | NFR-001, NFR-002 | fused GPS and own sensors (RULE-007) | not yet | none | not yet |
| Ease of change | NFR-010 | anti-corruption adapters (P3) | not yet | none | not yet |
| Payroll kept apart | NFR-012 | own zone, store, gateway and sign-in realm; no event or call to traffic (P6) | not yet | none | not yet |
| Time to pay | NFR-013 | one batch per pay run inside payroll | not yet | none | not yet |

## Known limitations

None accepted yet.

## Open questions

- OPEN-001, OPEN-002, OPEN-005, OPEN-006: the outside technology
- OPEN-009: how availability is measured
- OPEN-026: payroll's own availability and time targets
- OPEN-028: build or buy the pay calculation

Philosophy, patterns in use and assessment pages are not written: they describe code, and there is none yet.
