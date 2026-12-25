# SNS grade: retry/satnav/docs against the 40-item key

Paths are relative to /tmp/claude-0/s/590819761360/scratchpad/retry/satnav/docs. Brief: Y = direct basis, P = hint, N = none.

| # | Item (short) | Brief | Score | Evidence |
|---|---|---|---|---|
| 1 | User actor, consumer of nav info | Y | 1 | requirements/context.md: "User with a receiver", CTX-001 |
| 2 | Operator, Maintainer; boundary decision and why | Y | 1 | requirements/context.md CTX-006, "system serves them" (customer view; no turnkey alternative) |
| 3 | External power/comms actors, primary + backup | Y | 1 | requirements/context.md CTX-007, CTX-008; UC-010, UC-011 |
| 4 | Atmosphere/space as regulated medium | Y | 1 | requirements/context.md CTX-009, external systems list |
| 5 | Mission-level packages: services, operate, maintain | Y | 1 | requirements/README.md: navigation-service, operations, maintenance (+ constellation) |
| 6 | Initialize / normal / special / terminate ops | P | ½ | covered by UC-004/005, UC-002/008, UC-006, UC-009, not framed as these four |
| 7 | Satellite initialization flow | Y | 1 | UC-004 README steps 1-8 + UC-005 steps 1-6 (prep, lift-off, separation, acquire, placement, checkout, first transmission) |
| 8 | Black-box first, then white-box allocation | N | ½ | system-level use cases then hexagon design per UC; no explicit black/white-box allocation step |
| 9 | Prep: activate facilities, check satellite, mate to launcher | P | ½ | UC-004 README step 3 "fuelling, final tests, mating to the launcher"; no facility activation |
| 10 | Normal-ops ground functions list | P | ½ | station keeping UC-008, alarms FR-028/029, power UC-010, integrity UC-003; no propellant/life mgmt or procedures |
| 11 | Secondary/failure scenarios carry real-time load | Y | 1 | extensions in every UC; UC-006 anomaly, UC-003, NFR-022 |
| 12 | Per-segment UCs: ground commands, launch/satellite execute | P | ½ | UC-004 step 6-7 ground commands satellite; no segment-level use cases |
| 13 | Three FRs: provide, operate, maintain | Y | 1 | requirements/README.md capability files; product/discover.md REQ list |
| 14 | Reliability, accuracy, redundancy NFRs | Y | 1 | requirements/system.md NFR-007, NFR-008; navigation-service.md NFR-005; OPEN-002 |
| 15 | Automation, maintainability, extensibility, long life | Y | 1 | requirements/system.md NFR-010, NFR-014, NFR-015; maintenance.md NFR-027 |
| 16 | Standards + COTS constraints | Y | 1 | requirements/context.md CTX-010, CTX-011; system.md NFR-013 |
| 17 | 168 h timeline allocated across UCs, parallel steps | P | ½ | constellation.md NFR-019; UC-004 campaign clock warn at 120 h; no per-step allocation |
| 18 | Supplementary spec + glossary | N | 1 | requirements/system.md "applies everywhere"; ontology/README.md Concepts table with meanings |
| 19 | Frequency allocation as requirement, responsibility per segment | P | ½ | requirements/system.md NFR-011; UC-005 compliance test; no allocation to ground/launch/satellite |
| 20 | Coverage open, major risk, resolve by simulation | Y | ½ | requirements/context.md OPEN-001, CTX-002/003; not raised as a major risk with simulation |
| 21 | Segments as top-level objects, justified | P | ½ | context.md space and ground segments; top level is really five hexagons (architecture/hexagons.md) |
| 22 | Satellite bus + payload; launcher with stages | N | 0 | only "payload hardware" in UC-001 README; no bus, no launcher model |
| 23 | Constellation with spares; position vs navigation info | P | ½ | ontology/constellation/satellite.md Stored spare; constellation.md in-orbit spare; distinction only implicit |
| 24 | Satellite lifecycle states | P | 1 | ontology/constellation/diagrams/satellite-states.puml (Stored ... Operational, Unusable, Retired) |
| 25 | Four segments: Ground, Launch, Satellite, User | P | ½ | context.md: two segments in scope; launch provider and receivers external |
| 26 | Inter-segment interfaces (launch support, position info) | P | 1 | architecture/interfaces.md I1 satellite to receivers, I14 launch provider |
| 27 | Redundancy per segment | P | ½ | hexagons.md Availability (twin centres, 5 uplink stations); spares; no launch or user-equipment redundancy |
| 28 | Two dispersed ground sites, two launch sites, takeover | N | ½ | overview.md physical view prime/standby centre; UC-014 takeover; no launch sites, no disaster rationale |
| 29 | Ground subsystems (CC, TT&C, sensor, gateway, UI) | N | 1 | overview.md: control centres, uplink stations, monitoring stations, operator console; gateway missing |
| 30 | Launch and satellite segment subsystems | N | 0 | launch bought (context.md out of scope); satellite internals not modelled |
| 31 | User segment: receiver, processor, UI | P | 0 | receivers explicitly out of scope (context.md) |
| 32 | Early behavioural prototype/simulation of critical flow | N | ½ | product/plan.md proof of concept (drift simulation), simulated week; not of the initialization flow |
| 33 | Recursive level-by-level decomposition | N | 0 | each UC planned vertically (usecases/*/plan.md) |
| 34 | NFRs apportioned to elements in a table | P | 1 | architecture/hexagons.md Time budget (NFR-001, 021-025 per hop) |
| 35 | HW/SW/manual allocation, build/buy/subcontract | P | ½ | NFR-013 COTS, launch bought, hexagon per subcontractor, FR-031 manual mode; no HW/SW allocation |
| 36 | Gateway hides network; computing in control centre | N | ½ | adapters and ports hide links (hexagons.md, interfaces.md); no gateway subsystem |
| 37 | Units of team ownership, central team owns interfaces | Y | 1 | overview.md Development view (repo per hexagon, ICD repo); context.md CTX-015 |
| 38 | Change: other GNSS signals, receiver impact | P | 0 | GPS/GLONASS/Galileo only as benchmarks (navigation-service.md); no change scenario |
| 39 | Change: search-and-rescue beacon | N | 0 | navigation-service.md line 65: SAR relay "rejected"; no impact analysis |
| 40 | Change: replace ground HW/telecom standards, contained | P | ½ | protected variations (UC-001 payload, UC-013), standard-interface adapters; no explicit scenario |

**Total: 25.5 / 40**

**On items with brief basis Y or P (30 items): 21.5 / 30** (the 10 N items scored 4 / 10).

- Strongest: context and requirements (items 1-5, 13-16 all full): every brief actor, function, quality target and constraint is captured with IDs, verification and open questions.
- Strong: satellite lifecycle, initialization flow and failure scenarios (7, 11, 24), plus NFR apportionment in a time-budget table and subcontract ownership by hexagon (34, 37).
- Weakest: the chapter's systems-engineering spine is replaced by a software (hexagon/DDD) decomposition: no four-segment model, no launch or user segment, no satellite bus/payload, no recursive segment-to-subsystem method (21-22, 25, 30-31, 33).
- Weak: no change-scenario analysis at all (38-40); search and rescue was considered and rejected rather than impact-analysed.
- Partial: the 168 h budget is a deadline with a warning, not allocated across steps; coverage is open but not treated as a simulation-resolved risk (17, 20).
