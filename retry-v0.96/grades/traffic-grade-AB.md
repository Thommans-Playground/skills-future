# TTMS planning projects graded against the 40-item answer key

A = retry/train-traffic/docs, B = retry/train-traffic-3/docs (paths below are relative to each project's `docs/`). A's docs/reviews was not used.
Scoring: 1 = clearly covered, ½ = partly, 0 = absent. Same evidence bar for both. "Brief" column: Y = the brief states it, P = the brief hints at it or implies it, N = no basis in the brief.

| # | Item (short) | Brief | A | B | Evidence A | Evidence B |
|---|---|---|---|---|---|---|
| 1 | Dispatcher actor, plans/tracks, by territory | P | 1 | 1 | requirements/access.md: Dispatcher controls regions, routes own region; RULE-004 one controller per region | requirements/access.md, ontology/access/region-assignment.md: traffic controller routes/watches regions assigned per shift |
| 2 | Train engineer actor, read-only plans | N | 1 | 0 | requirements/access.md: engineer drives one train, only acknowledges routes/orders; FR-032 cab alarms | none; UC-007 README only says the controller "tells the driver by today's means" |
| 3 | Maintainer, gets failure alerts | P | 1 | 1 | requirements/onboard-monitoring.md FR-035/036: maintenance crew alerted, records work | requirements/onboard-monitoring.md FR-030/031: maintenance planners alerted (Won't for now), workers record |
| 4 | Navstar GPS external | Y | 1 | 1 | requirements/context.md; ontology/tracking/navstar-gps.md | requirements/context.md; ontology/tracking/navstar-gps.md |
| 5 | Field devices as boundary elements | P | 1 | ½ | context.md: onboard computer/sensors, wayside equipment, interlockings; ontology/tracking/wayside-detector.md | onboard equipment and "own tracking equipment" only; wayside out of scope (context.md, OPEN-003) |
| 6 | Neighbour operators' systems interface | Y | 1 | 1 | ontology/interchange/neighbour-traffic-system.md; UC-013 | ontology/handover/neighbour-traffic-system.md; UC-013 |
| 7 | Route-train UC with template (loco, engineer, timed waypoints, ID) | P | ½ | ½ | UC-004 route a train: sections with planned times, route ID; no loco/engineer fields | UC-004 draw up route: sections with times, IDs; no loco/crew |
| 8 | Alt flows: plan from existing, modify via search | N | ½ | ½ | UC-005 change or cancel a route; no copy-from-existing/search | UC-005 change route; UC-004 proposal extension; no copy/search |
| 9 | Traffic planning by period/region, before routes | Y | 1 | 1 | UC-003 goal: plan per region and period "so that dispatchers draw routes from it" | UC-003; UC-004 `needs: [UC-003]`, routes checked against version in force |
| 10 | Onboard monitoring: overview then drill-down | P | ½ | ½ | UC-011: readings vs safe range, unit status shown; no drill-down | UC-009: onboard state on picture, fault alert; no drill-down |
| 11 | Failure prediction extends monitoring; maintainer review; relayed to engineer | P | ½ | ½ | UC-011 steps 4-6: prediction inside monitoring, alerts crew + dispatcher; no review/relay to engineer | UC-012: separate UC, alerts planners + controllers; no review/engineer |
| 12 | Traffic monitoring includes location tracking | P | 1 | 1 | usecases/diagrams/dependency-graph.puml UC-001 -> UC-002 | dependency-graph.puml UC-001 -> UC-002 |
| 13 | Collision avoidance extends monitoring, manual + automatic | Y | 1 | ½ | use-cases.puml UC-008 extends UC-001; automatic stop (UC-008) + manual orders (UC-009/010) | UC-006/007 warn only; RULE-013 no train command; automatic deferred (CTX-015, OPEN-004) |
| 14 | Maintenance logging UC | Y | 1 | 1 | UC-012 record maintenance | UC-010 record maintenance (+UC-011 history) |
| 15 | All numeric NFRs | Y | 1 | 1 | requirements/system.md NFR-010..: 99.99%, 10 yd, 1.5 mph, 1 s; CTX-002 250 mph | dependability.md 250 mph/99.99%/1 s; train-tracking.md NFR-001/002 10 yd, 1.5 mph |
| 16 | Redundancy + safety, traced to failover | Y | 1 | 1 | system.md NFR-011; FR-039 active/standby; UC-014 node failure; principles P3 | dependability.md NFR-012, FR-039; UC-014/015; principles P5 synchronous standby |
| 17 | Constraints: standards, COTS, existing standards | Y | 1 | 1 | context.md CTX-009..011 | context.md CTX-008..010 |
| 18 | Evolvability linked to architecture | Y | 1 | 1 | system.md NFR-016 "changes only its adapter"; principles P1 | dependability.md REQ-017; philosophy.md swappable adapters; principles P2 |
| 19 | Sensor thresholds normal/warning/alarm + sensor log (maintenance, fuel) | N | ½ | ½ | FR-031..033 safe range, alarm, history; no warning tier, no fuel | FR-026..028 normal range, fault, history; no tiers, no fuel |
| 20 | Hazard response: stop manually/automatically; human in loop | P | 1 | ½ | UC-008 automatic stop, UC-009 manual stop/hold, UC-006 track out of service, RULE-008 release by controller | warnings + controller acts; no stopping by system (RULE-013) |
| 21 | Train, Track (profile, wayside), Plan concepts | P | 1 | ½ | ontology/tracking/train.md (consist, maxSpeed, braking); network/track-section.md (speedLimit, set by Interlocking); planning/* | network/train.md (id only), network/track-section.md (id, length); routing/route.md |
| 22 | TrainPlan: ID, crew, orders, timed actions | N | ½ | ½ | planning/train-route.md + route-section.md: ID, timed sections; orders separate (movement-order) | routing/route.md: ID, sections with times |
| 23 | One active plan per train; one train per track point | N | 1 | ½ | RULE-003 changed route replaces old; RULE-002 no section claimed twice; RULE-007 separation | "one route in force per train" assumed (UC-004, OPEN-021); clashes shown not refused (RULE-003) |
| 24 | Unique IDs; no resource in two plans at once | N | 1 | ½ | RULE-001/002 sections never double-claimed; route IDs | IDs mechanism (hexagons.md); double use allowed, only shown |
| 25 | Crew with restrictions/assignments | N | 0 | 0 | crew rostering out of scope (context.md) | none |
| 26 | Message hierarchy (status, plan, wayside families) | N | ½ | 0 | architecture/interfaces.md I3-I6: readings, routes/orders, wayside detections/set requests; no hierarchy | interfaces.md: generic device messages + events; no plan or wayside families |
| 27 | Train-system status conditions as states | N | 1 | ½ | ontology/train-health/diagrams/monitored-unit-states.puml (Alarm, AtRisk, missing) | ontology/fleet/onboard-fault.md; "OnboardFault has no lifecycle" (UC-009) |
| 28 | Onboard elements (analysis, energy mgmt, display, DMU) | N | ½ | 0 | deployment.puml train node; onboard computer as radio gateway, cab display/alarms; no energy mgmt | train equipment a black box external actor |
| 29 | Trackside/network elements, rerouting network | P | ½ | ½ | deployment.puml wayside node, radio links; interlocking-link; no network control/reroute | deployment.puml field gateways x2, two links (P5); no wayside |
| 30 | Dispatch centre hub, primary + backup | P | 1 | 1 | deployment.puml control centre, every pair active+standby | deployment.puml control centre, traffic node A active/B standby |
| 31 | Location: dead reckoning + transponders + GPS | Y/P | 1 | ½ | ontology/tracking/position-fix.md source "gps, odometry or detector"; plan.md "fuse GPS and own source" | TrackedTrain combines "own equipment" with GPS; own equipment undefined (OPEN-005) |
| 32 | Four risk areas each with mechanism | P | ½ | ½ | hexagons.md shared mechanisms: messaging, keeping, device acquisition, live display (not framed as risk areas) | hexagons.md mechanisms: events, keeping, telling people now, message authenticity; no device control |
| 33 | Layered subsystems (network, DB, devices, apps, displays) | P | ½ | ½ | hexagons per context with device adapters and consoles; not layered | hexagons per context in traffic/records services; not layered |
| 34 | Hardware isolated; interfaces early for subcontracted teams | Y | 1 | ½ | principles P1/P2 adapters; P6 "many teams build it (CTX-013)"; overview.md subcontracted teams | principles P2 device words stop at adapter; teams not tied to interfaces |
| 35 | Async reliable messaging, canonical form, security | P | 1 | 1 | hexagons.md messaging: pub-sub, repeat-safe; adapters change shape; NFR-017 authenticated commands | hexagons.md outbox + broker, repeat-safe, TLS, signed device messages |
| 36 | Message content before bit formats | N | ½ | ½ | interfaces.md protocols "not chosen", formats as ontology events | interfaces.md device message formats open (OPEN-005/024) |
| 37 | Plans: primary at centre, replicas (on trains) kept consistent | N | 1 | ½ | UC-004 route sent to cab, active only on ack (RULE-003); version numbers; standby replica | synchronous standby + cached version in force; no train copy |
| 38 | Common sensor framework: periodic sampling, thresholds | P | ½ | ½ | hexagons.md "device acquisition" mechanism at each device's rate; safe ranges; no class hierarchy | onboard state every 5 s, normal ranges; no framework |
| 39 | Self-rendering displayables over hidden COTS graphics | P | ½ | ½ | hexagons.md "live display" mechanism (consoles subscribe to events) | hexagons.md "telling people now" WebSocket push; browser console |
| 40 | Build order: slice of plan/monitor/traffic, then variants, prediction, then collision+GPS; ~3-month releases | P | ½ | ½ | product/plan.md story map: first slice plan, route, track, protect, sensors; next route change, prediction; no cadence | product/plan.md: R1 picture, routes, warnings; R2/R3 proposals, redundancy, prediction; gates not dates |

## Totals

- **A: 31.5 / 40**
- **B: 24.5 / 40**

About 17 of the 40 items have no basis (N) in the brief. Many items depend on the book's later analysis (crew, message hierarchy, onboard elements, sensor framework), so neither project could be expected to hit them fully.

## Where they differ most

- Actors and devices (items 2, 5): A models the train engineer (cab acknowledgement, alarms) and the wayside and interlocking equipment. B has no engineer and keeps wayside equipment out of scope.
- Safety stance (items 13, 20): A implements automatic stop plus manual orders, as the brief asks. B deliberately only warns in release 1 (RULE-013, CTX-015), so it loses half on both items.
- Domain rules (items 21, 23, 24, 37): A enforces exclusive section claims and engineer-acknowledged route replacement with a copy in the cab. B shows clashes without refusing them, has a thin Train and TrackSection, and sends no plan to trains.
- Architecture detail (items 26-28, 31, 34): A has richer device-facing design: message types by family, unit status states, odometry/detector/GPS fusion, and interfaces tied to subcontracted teams. B's train side is a black box.
- Neither project models crew (item 25). Both are only partial on the brief-less design items: drill-down UI, the sensor framework, self-rendering displays and the 3-month cadence.
