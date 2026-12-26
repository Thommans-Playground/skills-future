# TTMS grading: Project A (retry-v0.95/train-traffic) vs Project C (retry-v098/plan-ch9)

Key: traffic-answer-key.md (40 items, 1 / ½ / 0). Brief basis: Y direct, P hint, N none.
Paths: A = wms-repo/retry-v0.95/train-traffic/docs (reviews/ ignored), C = retry-v098/plan-ch9/docs.

| # | Item (short) | Brief | A | C | Evidence (A / C) |
|---|---|---|---|---|---|
| 1 | Dispatcher: creates/changes plans, tracks trains, by territory | P | 1 | 1 | A requirements/access.md: draws/changes routes, display, "own" regions / C requirements/access.md + UC-003, UC-004: asks for and approves routes, watches own region |
| 2 | Train engineer: operates train, onboard monitoring, read-only plans | N | 1 | ½ | A access.md, UC-004 s6, UC-011 3a: engineer in cab, sees route, acks, amber unit alarms / C access.md: Driver has no rights; only alerted in UC-005 |
| 3 | Maintainer: maintains systems, gets failure alerts | P | 1 | ½ | A UC-011 s5: FailureRiskRaised alerts maintenance crew; UC-012 / C UC-008 records; UC-007 warns dispatchers only |
| 4 | Navstar GPS as external system | Y | 1 | 1 | A requirements/context.md, ontology/tracking/navstar-gps.md / C context.md, ontology/train-tracking/navstar-gps.md |
| 5 | Field devices as boundary (transponders, wayside, onboard sensors) | P | 1 | 1 | A context.md: onboard computer and sensors, wayside equipment and interlockings, wayside detectors / C context.md: trackside equipment, onboard computer; location-sensor.md |
| 6 | Neighbouring operators' systems as interface | Y | 1 | 1 | A UC-013, ontology/interchange / C context.md, UC-003 *d, NFR-005 |
| 7 | Route-train UC with template (locos, engineers, waypoints/times, unique ID) | P | ½ | ½ | A UC-004: sections with planned times; no loco or crew / C UC-003: route steps with entry times; no loco or crew |
| 8 | Alt flows: create from existing, modify, via search | N | 1 | ½ | A UC-005 change/cancel route; UC-003 s1 looks up plans, copies an earlier one / C UC-003 *a: reroute only when a section closes; no copy, no edit |
| 9 | Traffic planning by period and territory, before train plans | Y | ½ | ½ | A UC-003 is there, but UC-004 1b routes with no plan / C UC-002 is there, but UC-003 2b routes with no plan |
| 10 | Onboard monitoring: overview, drill into flagged system | P | ½ | ½ | A UC-011: units on display, Alarm amber; no overview then drill-down flow / C UC-006 s4-5: train's onboard state, out-of-range alert; no drill-down |
| 11 | Failure prediction extends monitoring: maintainer alert, review, relay to engineer | P | ½ | ½ | A UC-011 s4-6: prediction inside monitoring, alerts crew and dispatcher; no review or relay / C UC-007: separate UC, warns dispatcher only |
| 12 | Traffic monitoring includes location tracking | P | 1 | 1 | A UC-002 needs UC-001 / C UC-004 needs UC-001 |
| 13 | Collision avoidance (extension of monitoring), manual + automatic | Y | 1 | 1 | A UC-008 5a auto stop + UC-009 orders (extends UC-001) / C UC-005 s4 brake command + *a stop order |
| 14 | Maintenance logging UC | Y | 1 | 1 | A UC-012 / C UC-008 |
| 15 | Numeric NFRs: 250 mph, 99.99%, 10 yd, 1.5 mph, 1 s | Y | 1 | 1 | A system.md NFR-010..014, collision-avoidance.md NFR-005 / C system.md NFR-004,007,009; train-tracking.md NFR-001/002 |
| 16 | Redundancy and safety traced to failover | Y | 1 | 1 | A NFR-009/011, UC-014, hexagons.md redundancy / C NFR-003/008, principles.md P2, UC-005 *c |
| 17 | Constraints: standards, COTS, existing standards | Y | 1 | 1 | A context.md CTX-009..011 / C context.md CTX-005..007 |
| 18 | Evolvability linked to architecture | Y | 1 | 1 | A NFR-016, change only the adapter / C NFR-010, principles.md P3 |
| 19 | Sensor thresholds (normal/warning/alarm) + sensor log for maintenance and fuel | P | ½ | ½ | A UC-011: safe range, Alarm, AtRisk, reading history; no warning band, no fuel / C UC-006, RULE-013: normal range only; no fuel |
| 20 | Hazard stops (runaway, track failure, collision), human in the loop | P | ½ | ½ | A UC-008/009 auto and manual stop; UC-006 track out of service; no runaway / C UC-005 auto and manual; closed section reroute; no runaway |
| 21 | Train, Track (profile, grade, wayside), Plan as core concepts | P | ½ | ½ | A tracking/train.md (braking curve), network/track-section.md (speed limit), planning/ / C railway/train.md, track-section.md (length, status), routing/; no grade in either |
| 22 | TrainPlan: ID, crew, general orders, timed actions | N | ½ | ½ | A planning/train-route.md + route-section.md (times); orders apart / C routing/route.md + route-step.md; no crew or orders |
| 23 | One active plan per train; one train per track point | N | 1 | ½ | A ontology/README.md: one Active route per train; RULE-002/012 no double claim / C RULE-001 no overlapping reservations; one-route rule only implied by superseded |
| 24 | Unique plan IDs; no resource in two plans at once | N | ½ | ½ | A RULE-001/002: track sections only / C RULE-001: track sections only; no loco or crew |
| 25 | Crew with work restrictions in plans | N | 0 | 0 | absent / absent |
| 26 | Message hierarchy (abstract base; status, plan, wayside families) | N | 0 | 0 | flat event table only / flat event table only |
| 27 | Train system status as states or severity | N | 1 | ½ | A train-health/monitored-unit.md: Normal / AtRisk / Alarm / C reading-out-of-range.md: in or out of range only |
| 28 | Onboard elements (analysis, energy mgmt, display, DMU) | N | ½ | ½ | A onboard computer as gateway + cab display (uc-009-cab-modes.puml) / C onboard computer only; no energy management in either |
| 29 | Trackside and network elements; network rerouting on failure | P | ½ | ½ | A interfaces.md wayside and interlockings; UC-014 1a link alerts / C interfaces.md trackside, radio link in 2 copies (hexagons.md Availability) |
| 30 | Dispatch centre hub with primary + backup computers | P | 1 | 1 | A overview.md Physical: active/standby nodes in control centre / C overview.md Physical: two control sites, service pairs |
| 31 | Location from dead reckoning + transponders + GPS | P | 1 | ½ | A UC-001: GPS, odometry and detector passages fused / C UC-001: GPS + "own sensors", left open (location-sensor.md, OPEN-002) |
| 32 | Four risk areas (network, distributed DB, HMI, devices), each with a mechanism | P | ½ | ½ | A hexagons.md mechanisms cover all four (messaging, keeping, live display, device acquisition), not framed as risks / C hexagons.md events, keeping, radio link; no HMI mechanism |
| 33 | Layered subsystems (network, DBs, devices, user apps, shared displays) | P | ½ | ½ | A hexagons by context; adapters stand in for layers / C same |
| 34 | Hardware behind interfaces; interfaces early for subcontracted teams | Y | 1 | ½ | A NFR-015/016; strategy.md: architecture group owns ports for teams; principles P6 / C NFR-010, P3; overview.md only names a repo per service |
| 35 | Async reliable messaging, canonical form, radio-independent; crypto, error correction | P | 1 | 1 | A hexagons.md messaging (pub-sub, repeat-safe), device adapters, signed commands / C hexagons.md events (at least once, idempotent), P3, interfaces.md encrypted links; no error correction in either |
| 36 | Message content before bit formats | N | ½ | ½ | A api/*.md content; interfaces.md "existing protocol" / C api/*.md content; wire format not chosen |
| 37 | Primary plan at centre, replicas on trains, broadcast + locking | N | ½ | ½ | A route sent to cab, ack before Active (RULE-003), version locks / C route sent to train and trackside and resent until confirmed, reservation version lock |
| 38 | Sensor framework: hierarchy, periodic sampling, threshold notify | P | ½ | ½ | A device acquisition mechanism, set read rate, safe range / C onboard-reading + normal-range; no hierarchy |
| 39 | Self-rendering display objects over hidden COTS graphics | P | ½ | ½ | A hexagons.md live display, graphics product not chosen / C shared console + read model (hexagons.md) |
| 40 | Build order: vertical slice (plan, monitoring, traffic), later variants, prediction, collision, GPS; ~3-month releases | P | ½ | ½ | A product/plan.md: first slice spans all; collision and tracking come first; no cadence / C product/plan.md: same pattern |

## Totals

| | A | C |
|---|---|---|
| All 40 items | **29.0** | **25.5** |
| 29 items with brief basis Y or P | **22.5** | **21.0** |
| 11 items with no brief basis (N) | 6.5 | 4.5 |

## Where C is stronger or weaker than A

- C scores no higher than A on any item. It is lower on 7 items (2, 3, 8, 23, 27, 31, 34), each by ½.
- Weaker on actors: C's driver has no rights, and C's maintenance engineer only records work. A alerts the maintenance crew on failure risk and gives the engineer a cab that shows routes and alarms.
- Weaker on detail with no brief basis: C has no route-change use case, no explicit one-route-per-train rule, and no Normal/AtRisk/Alarm states. It leaves location sources open instead of fusing odometry and detectors.
- Weaker on parallel teams: A ties the shared ports to subcontracted teams. C only names a repository per service.
- Stronger in ways the key does not score: C's 8 use cases match the book's 8 one for one, including a separate predict-failure use case. It also has a time budget and an availability budget per part, and plans encrypted links.
- On the 29 items the brief supports, the gap shrinks to 1.5 points. Most of A's lead comes from items with no brief basis.
