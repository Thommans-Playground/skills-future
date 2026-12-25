# Train traffic: projects A and C graded against the 40-item key

A = retry/train-traffic/docs, C = retry/train-traffic-4/docs (paths below are relative to those folders; docs/reviews ignored).
Scoring: 1 = clearly covered, ½ = partly, 0 = absent. Both projects held to the same evidence bar.
Brief column: Y = the brief gives a direct basis, P = some basis (a hint), N = none (comes only from the book's later analysis/design).

| # | Item (short) | Brief | A | C | Evidence A | Evidence C |
|---|---|---|---|---|---|---|
| 1 | Dispatcher actor, plans and tracking, by territory | P | 1 | 1 | requirements/context.md CTX-006, one dispatcher per region; usecases/diagrams/use-cases.puml | requirements/context.md CTX-001; use-cases.puml |
| 2 | Train engineer: operates, monitors, read-only plans | P | 1 | ½ | access.md: engineer only acknowledges, cannot change routes; onboard-monitoring.md FR-032 alarms in cab | context.md: "driver ... no console of their own"; gets routes/orders only, onboard alerts go to the dispatcher |
| 3 | Maintainer: maintains, gets failure alerts | P | 1 | 1 | FR-035 alert goes to maintenance crew; UC-012 | onboard-monitoring.md FR-026 alert to depot maintainers; UC-011 |
| 4 | Navstar GPS external system | Y | 1 | 1 | use-cases.puml, ontology/tracking/navstar-gps.md | use-cases.puml, ontology/tracking/navstar-gps.md |
| 5 | Field devices as boundary (transponders, wayside units, onboard sensors) | P | 1 | 1 | wayside detector, interlocking, onboard computer actors; interfaces.md I2-I6 | track-side equipment, onboard equipment; interfaces.md I10-I12 |
| 6 | Neighbour operators' systems as external interface | Y | 1 | 1 | UC-013; interfaces.md I7 | UC-012; interfaces.md I13; NFR-015 |
| 7 | Route-a-train use case with template fields, unique ID | P | ½ | ½ | UC-004: sections with a planned time each, routeId; no locomotive/engineer fields | UC-005: sections only, no times; routeId |
| 8 | Plan from existing / modify existing, via search | N | ½ | ½ | UC-005 change or cancel; UC-003 copy of an earlier plan (traffic plan, not route) | UC-006 change or cancel; UC-009 5a revise from published |
| 9 | Traffic planning by period and region, before train plans | Y | ½ | ½ | UC-003 by region and period; but UC-004 1b routes without a plan | UC-009 by region and period; but UC-005 2a routes without a plan |
| 10 | Onboard monitoring: overview, then drill into flagged system | P | ½ | ½ | UC-011 per-unit readings, Alarm shown in amber; no overview/drill-down flow | UC-010 OnboardStatus on region view, alert ack; no drill-down |
| 11 | Failure prediction extends monitoring; maintainer review relayed to engineer | P | ½ | ½ | UC-011 step 5 alerts dispatcher and crew; dispatcher decides; no review loop to engineer | UC-010 3a forecast alert to dispatcher and maintainers; no review loop |
| 12 | Traffic monitoring always includes location tracking | P | 1 | 1 | usecases/diagrams/dependency-graph.puml UC_001 then UC_002 | dependency-graph.puml UC_001 then UC_002 |
| 13 | Collision avoidance extends monitoring, manual and automatic | Y | 1 | 1 | use-cases.puml UC008 <<extend>> UC001; FR-026 auto stop, FR-027 manual | UC-003 (after UC-002) 5a auto brake; UC-004 manual stop; FR-016-018 |
| 14 | Maintenance logging use case | Y | 1 | 1 | UC-012 record maintenance | UC-011 record maintenance |
| 15 | Numeric NFRs: 250 mph, 99.99%, 10 yd, 1.5 mph, 1 s | Y | 1 | 1 | context.md CTX-002; system.md NFR-010, 012-014 | system.md NFR-009, 010, 012-014 |
| 16 | Redundancy and safety explicit, traced to failover | Y | 1 | 1 | NFR-009, NFR-011; overview.md active/standby; UC-014 | NFR-008, NFR-011; overview.md quality table, active-standby on two sites; UC-013 |
| 17 | Constraints: standards, COTS, existing standards | Y | 1 | 1 | context.md CTX-009-011 | context.md CTX-007-010; NFR-018, NFR-019 |
| 18 | Evolvability linked to architecture | Y | 1 | 1 | NFR-016 "changes only its adapter"; layer check | NFR-017 same; overview.md P6 adapters |
| 19 | Sensor thresholds (normal/warning/alarm) and sensor log | P | ½ | 0 | FR-031-033 safe range, alarm, readings kept as history; no warning band, no fuel use | FR-022-023: train reports a fault state; no reading ranges, no sensor log |
| 20 | Stop on hazards manually/automatically; human in loop | P | ½ | ½ | collision auto/manual stops; UC-006 section out of service; release only by dispatcher (FR-028); no runaway/track-failure stop | collision auto brake/manual stop; no other hazards; no human-in-loop rule |
| 21 | Train, Track, Plan as core concepts | P | 1 | 1 | ontology tracking/train.md, network/track-section.md, planning/traffic-plan.md, train-route.md | ontology rail-network/train.md, track-section.md, routing/route.md, traffic-planning |
| 22 | TrainPlan: ID, crew, orders, time-ordered actions | N | ½ | ½ | train-route.md: routeId, sections with planned times; orders separate (movement-order.md); no crew | route.md: routeId, sections; planned-path.md has times; train-order.md separate; no crew |
| 23 | One active plan per train; one train per track point | N | ½ | ½ | RULE-002 section claimed by one route; no "one active route per train" | RULE-001 no section in two routes; UC-005 5b occupied check; no one-route-per-train |
| 24 | Unique plan IDs; no resource in two plans at once | P | 1 | 1 | RULE-001 plan services do not overlap, RULE-002; routeId | RULE-001, RULE-005; routeId |
| 25 | Crew with work restrictions in plans | N | 0 | 0 | crew rostering out of scope (context.md) | crew process "outside" (access.md) |
| 26 | Message hierarchy (status, plan, wayside families) | N | ½ | ½ | flat domain events per context (interfaces.md I8); no hierarchy | flat versioned events on the bus (interfaces.md I2-I8); no hierarchy |
| 27 | Train-system status as states/severity | N | 1 | ½ | ontology/train-health/monitored-unit.md Normal / AtRisk / Alarm | fleet-health/alert.md Raised/Ack/Cleared, kinds fault/forecast; no severity |
| 28 | Onboard elements: analysis, energy mgmt, display, comms gateway | N | ½ | ½ | onboard computer (existing) with cab display and radio link; no energy management | onboard unit with radio link; no energy management or display design |
| 29 | Ground terminal controllers, wayside units, network control rerouting | P | ½ | ½ | interlockings, detectors, radio links; no network rerouting element | track-side equipment, two WANs, two radio networks (hexagons.md Availability); no rerouting |
| 30 | Dispatch centre hub with primary and backup | P | 1 | 1 | overview.md control centre zone; active and standby pairs | overview.md control centres; active-standby on two sites |
| 31 | Location from dead reckoning, transponders, GPS | P | 1 | 1 | FR-012 GPS + odometry + wayside detectors | FR-011; UC-001 plan.md GPS fix, odometry, detection |
| 32 | Four subproblems each with a mechanism | P | 1 | ½ | hexagons.md Shared mechanisms: messaging, keeping, live display, device acquisition | hexagons.md: keeping and failover only; no display or device mechanism |
| 33 | Layered subsystems: network, databases, devices, user apps | N | ½ | ½ | hexagons with ports/adapters by context, not by layer | same pattern, nine hexagons |
| 34 | Hardware isolated behind interfaces; interfaces early for subcontractors | Y | 1 | 1 | NFR-015/016 adapters; overview.md one service per context for subcontracted teams | NFR-017; overview.md bus contracts are the team boundary |
| 35 | Async, reliable messaging, canonical form, security anticipated | P | 1 | 1 | hexagons.md messaging: pub-sub, safe to repeat; adapters translate; command authentication | pub-sub bus; signed sequence-numbered train messages; TLS |
| 36 | Message content before bit formats | N | ½ | ½ | events from ontology; protocols "not chosen" | event contracts v1; formats open |
| 37 | Primary plan + replicas on trains, kept consistent | N | ½ | ½ | store replicated to standby; route held on onboard computer; version numbers | synchronous replication to twin site; route sent to train |
| 38 | Common sensor framework, periodic sampling, thresholds | P | 1 | ½ | hexagons.md device acquisition (one adapter per device type, at each device's rate) + safe-range alarm | SensorReading only for position sources; onboard state every 5 s; no thresholds |
| 39 | Displayable objects over shared display utilities, hidden COTS graphics | P | ½ | 0 | hexagons.md live display: consoles draw from events, graphics product hidden/unchosen | only "console adapter" and a view read model; no display design |
| 40 | Build order: vertical slice of primary flows, then variants; ~3-month releases | P | ½ | ½ | product/plan.md first slice: position, route from plan, protection, thin monitoring; variants next; no cadence | product/plan.md first slice: tracking, view, warning, manual route, onboard status; no cadence |

## Totals

- **A: 30.5 / 40**
- **C: 27.5 / 40**

Where the brief gives no basis (N items 8, 22, 23, 25, 26, 27, 28, 33, 36, 37): A 4.5 of 10, C 4 of 10. The gap comes mostly from items that have at least some basis in the brief.

## Where they differ most

- Onboard sensing (items 19, 27, 38): A models readings, safe ranges, alarm states (Normal/AtRisk/Alarm), a reading history and a shared device-acquisition mechanism. C leaves fault detection to the train and only relays fault states. A is 1.5 ahead here.
- Mechanisms (items 32, 39): A's hexagons page names messaging, keeping, live display and device acquisition, which match Booch's four mechanisms. C's mechanisms cover persistence and failover but have no display or device-acquisition design. A is 1.0 ahead.
- Train engineer (item 2): A keeps the engineer as an actor with a cab, alarms and read-only access. C reduces the driver to a receiver with no console. A is 0.5 ahead.
- Elsewhere they are almost the same: use cases, NFRs, constraints, redundancy and layering score the same, and both miss crew, the message hierarchy, energy management and the "traffic plan must exist" precondition.
- C's own strengths fall outside the key, so they do not score: sizing (2,000 trains), an availability budget, separation-check tactics, and a supervisor role.
