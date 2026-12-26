---
uid: 01a2aff2-8e30-7614-a4f2-a3e97c4cc49d
type: architecture
updated: 2026-12-26
status: draft
---

# Hexagons: one per bounded context

Each bounded context of the [ontology](../ontology/README.md) is one hexagon: a core with its rules, the ports it owns, and
the adapters at its edge. Six are for traffic; payroll is kept apart from them in its own zone (P6, NFR-012). Each is built as its own service, run as a redundant pair (NFR-008). Nothing here is agreed;
where a technology is not chosen, it is in Choices still open. Defaults are VBench's stack defaults (FastAPI, Postgres,
Next.js), since no `vbench.yaml` sets others.

```mermaid
flowchart LR
  RW["railway"] --> RO["routing"]
  RW --> TT["train-tracking"]
  RW --> CA["collision-avoidance"]
  RW --> TH["train-health"]
  RO --> TT
  RO --> CA
  RO --> TM["traffic-monitoring"]
  RO --> TH
  TT --> CA
  TT --> TM
  TT --> RO
  CA --> TM
  TH --> TM
  PY["payroll (kept apart: no edge)"]
```

## Context map as ports and adapters

| From | To | Relationship (from the ontology) | Port, owned by | Adapter | Why |
|---|---|---|---|---|---|
| railway | routing, train-tracking, collision-avoidance, train-health | open host / conformist | `railway.Network`, railway | `api/railway`, each caller's `railway/client` | one published model of the network |
| railway | routing | open host | `railway.Events` → `routing.OnSectionClosed` | `events/broker` | routing reacts to a closed section |
| routing | train-tracking, collision-avoidance, traffic-monitoring, train-health | customer-supplier | `routing.Events` (`route.issued`) | `events/broker` | each needs the route ahead |
| train-tracking | collision-avoidance, traffic-monitoring, routing | customer-supplier | `tracking.Events` | `events/broker` | each acts on every fix |
| collision-avoidance | traffic-monitoring | customer-supplier | `collision.Events` | `events/broker` | alerts in both regions |
| train-health | traffic-monitoring | customer-supplier | `health.Events` | `events/broker` | alerts on readings and predictions |
| NavstarGps, LocationSensor | train-tracking | anti-corruption layer | `tracking.ReceiveReadings` | `feeds/gps`, `feeds/location-sensors` | keep receiver formats out of the core |
| OnboardComputer | train-health | anti-corruption layer | `health.ReceiveOnboardReadings` | `feeds/onboard` | keep the onboard format out of the core |
| OnboardComputer | routing, collision-avoidance | anti-corruption layer | `routing.TrainLink`, `collision.TrainLink` | `radio/train` | routes and brake commands in the train's format |
| TracksideEquipment | railway, routing | anti-corruption layer | `railway.SectionStatus`, `routing.TracksideLink` | `trackside/fault-feed`, `trackside/routes` | existing equipment, its own protocol (OPEN-006) |
| NeighbouringOperatorSystem | routing | anti-corruption layer | planned: `routing.BoundaryHandover` | planned: `boundary/neighbour` | hand-over at the boundary (NFR-005, OPEN-005); no use case yet |
| payroll | the six traffic hexagons | separate ways | none | none | payroll must never reach a traffic function (NFR-012) |

## Shared mechanisms

| Mechanism | Broad (analysis) | How (design) | Lives in | Hexagons | Use cases |
|---|---|---|---|---|---|
| keeping | each aggregate is kept whole and survives a restart or a failed computer | Postgres per service, one transaction per aggregate, replicated to a standby (stack default; redundancy ADR open) | each hexagon's `Store` port, adapter `store/postgres` | all | UC-001, UC-002, UC-003, UC-004, UC-005, UC-006, UC-007, UC-008, UC-009, UC-010 |
| events | what one hexagon has done reaches the others, at least once, in order per train | a message broker, not chosen; every event carries an ID and consumers drop repeats (Idempotent Consumer) | each `Events` port; `events/broker`, `events/consumer` | the six traffic hexagons; never payroll (NFR-012) | UC-001, UC-003, UC-004, UC-005, UC-006, UC-007 |
| time | every hexagon reads the same time, to well under a second | host clocks synchronised to a common source (GPS time or network time, not chosen); a `Clock` port where a rule reads time | `Clock` ports | train-tracking, collision-avoidance, train-health, payroll | UC-001, UC-007, UC-009 |
| who is signed in | each console input carries the person, their role and, for a traffic role, their region | sign-in through an identity provider, not chosen; the token's role and region; payroll signs in through its own realm, so no payroll load reaches traffic sign-in (NFR-012) | `api/*` adapters | all with a console | UC-002, UC-003, UC-004, UC-005, UC-006, UC-008, UC-009, UC-010 |
| who may do what | a traffic role acts only in its own region; a payroll officer by role; a crew member on their own spells ([access](../requirements/access.md)); RULE-008 for alerts | a core policy `mayAct(person, action, region)` in each traffic hexagon; `mayAct(person, action, owner)` in payroll | core policy | all | UC-002, UC-003, UC-004, UC-005, UC-006, UC-008, UC-009, UC-010 |
| refusals | a refused action changes nothing, says why in business words, and is logged with who and when | a `Refused(code, message)` result; the web adapter maps it to its error code ([API pages](api/)) | core policy, `api/*` | all | UC-002, UC-003, UC-005, UC-008, UC-009, UC-010 |
| train radio link | routes, brake commands and driver alerts reach a train, and readings come back | one radio adapter shared by `routing.TrainLink`, `collision.TrainLink` and `feeds/onboard`; technology not chosen (OPEN-006) | driven ports, adapter `radio/train` | routing, collision-avoidance, train-health | UC-003, UC-005 |
| redundancy | every capability survives the failure of one computer or link (NFR-008) | each service as an active and a standby instance in two sites, the standby taking over on a missed heartbeat; not chosen | composition, deployment | all, payroll included until OPEN-026 is answered | UC-005 |
| history | every command and alert is kept with who, what and when | an append-only log table per hexagon | core policy, `Store` | all | UC-001, UC-002, UC-003, UC-004, UC-005, UC-006, UC-007, UC-008, UC-009, UC-010 |

## Time budget

Shares are assumed, to be measured by the first slice's probes.

| NFR | Target | Hop | Share |
|---|---|---|---|
| NFR-009 | 1 s | console to `api/*` (network in) | 150 ms |
| | | adapter in and the sign-in check | 50 ms |
| | | hexagon core | 150 ms |
| | | store | 150 ms |
| | | reply back to the console and drawn | 200 ms |
| NFR-011 | 1 s | `position.determined` through the broker to collision-avoidance | 200 ms |
| | | `CollisionDetector` | 150 ms |
| | | save the collision, publish `collision.threatened` | 150 ms |
| | | broker to traffic-monitoring and alert pushed to the consoles | 250 ms |

The driver alert goes out over the radio in parallel with the last two hops, within the same 1 s (radio share unknown until it is chosen).

## Availability

Figures per part are assumed, to be replaced by the chosen products' own; copies in two sites are taken as independent.

| NFR | Target | Part | Availability | Copies |
|---|---|---|---|---|
| NFR-007 | 99.99% | service instance | 99.5% | 2 |
| | | store | 99.9% | 2 |
| | | message broker | 99.9% | 3 |
| | | site network link | 99.9% | 2 |
| | | train radio link | 99.9% | 2 |

## Tactics

| NFR | Tactic | Where | Why | Turned down |
|---|---|---|---|---|
| NFR-009 | read model | traffic-monitoring, built from events | consoles read a region's picture many times a second; asking four hexagons each time would not answer within 1 s | query each hexagon per screen |
| NFR-011 | partition by region, nearby trains in memory | collision-avoidance | each fix is checked only against trains that could reach it | check every pair of trains |
| NFR-011 | cache section geometry and braking figures | collision-avoidance `railway/client` | they change rarely; a call per fix would eat the budget | call `railway.Network` per fix |

## railway

**Kind:** supporting · **Built as:** its own service, `railway-service`, as a redundant pair

### Why this hexagon

Regions, track sections, trains and onboard systems are reference data every other hexagon reads and none changes often (ontology: railway, Why this boundary). A service of its own, because six services read it and its fault feed from the trackside must stay up on its own.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| Region | its track sections | RULE-004 (via section status) | [Region](../ontology/railway/region.md) |
| Train | its onboard systems | — | [Train](../ontology/railway/train.md) |

Domain services: none. Events it publishes: `track-section.closed`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `railway.Network` | driving | call | regions, sections, trains and onboard systems by ID | routing, train-tracking, collision-avoidance, train-health, traffic-monitoring | five callers |
| `railway.SectionStatus` | driving | call | close or reopen a track section | trackside fault feed, dispatcher console | two callers |
| `railway.Store` | driven | call | keep regions and trains | core | a fake in tests |
| `railway.Events` | driven | event | `track-section.closed` | routing | others react without calling back |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `api/railway` | `railway.Network`, `railway.SectionStatus` | HTTP, FastAPI (stack default) |  |
| `store/postgres` | `railway.Store` | Postgres (stack default) |  |
| `events/broker` | `railway.Events` | not chosen | Choices still open |
| `trackside/fault-feed` | `railway.SectionStatus` | not chosen | Choices still open; OPEN-006, OPEN-016 |

## routing

**Kind:** core · **Built as:** its own service, `routing-service`, as a redundant pair

### Why this hexagon

Plans, routes and section reservations must stay consistent with each other (RULE-001); ERTMS/ETCS and railML keep route setting apart from train detection the same way (ontology: routing). A service of its own: it is core, changes for its own reasons, and must survive a failure elsewhere.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| TrafficPlan | its planned paths | RULE-001, RULE-002 | [TrafficPlan](../ontology/routing/traffic-plan.md) |
| Route | its route steps | RULE-002, RULE-003, RULE-004 | [Route](../ontology/routing/route.md) |
| SectionReservation | its slots, one section | RULE-001 | — |

Domain services: `Router`: draws up a route from the network, the plan and the reservations. Events it publishes: `route.issued`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `routing.PlanTraffic` | driving | call | submit a region's traffic plan | console | console and tests |
| `routing.RouteTrains` | driving | call | draw up, approve and reject routes | console | console and tests |
| `routing.OnSectionClosed` | driving | event | `track-section.closed` comes in | railway | events in |
| `routing.OnPositionDetermined` | driving | event | `position.determined` comes in: a train at its destination | train-tracking | events in |
| `routing.Plans` | driven | call | keep traffic plans | core | a fake in tests |
| `routing.Routes` | driven | call | keep routes | core | a fake in tests |
| `routing.Reservations` | driven | call | keep section reservations, one save per section | core | a fake in tests |
| `routing.Network` | driven | call | sections and their status, from `railway.Network` | core | a fake in tests |
| `routing.TrainLink` | driven | call | send a route to a train's onboard computer | core | a fake in tests; the radio is not chosen |
| `routing.TracksideLink` | driven | call | send a route to the trackside equipment along it | core | a fake in tests; the equipment is not chosen |
| `routing.Events` | driven | event | `route.issued` | tracking, collision, monitoring, health | others react without calling back |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `api/routing` | `routing.PlanTraffic`, `routing.RouteTrains` | HTTP, FastAPI (stack default) |  |
| `events/consumer` | `routing.OnSectionClosed`, `routing.OnPositionDetermined` | not chosen | Choices still open |
| `store/postgres` | `routing.Plans`, `routing.Routes`, `routing.Reservations` | Postgres (stack default) |  |
| `railway/client` | `routing.Network` | HTTP to `api/railway` |  |
| `radio/train` | `routing.TrainLink` | not chosen | Choices still open |
| `trackside/routes` | `routing.TracksideLink` | not chosen | Choices still open |
| `events/broker` | `routing.Events` | not chosen | Choices still open |

## train-tracking

**Kind:** core · **Built as:** its own service, `tracking-service`, as a redundant pair

### Why this hexagon

Fusing GPS and the system's own sensor readings changes for its own reasons: new sensors and hardware (CTX-008); TAF/TAP keeps position reporting apart from planning (ontology: train-tracking). A service of its own, close to the sensor feeds, so a sensor change touches only its adapters (NFR-010).

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| TrackedTrain | its latest fix | RULE-005, RULE-006, RULE-007 | [TrackedTrain](../ontology/train-tracking/tracked-train.md) |

Domain services: `PositionEstimator`: combines readings into a fix. Events it publishes: `position.determined`, `position.lost`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `tracking.ReceiveReadings` | driving | call | a sensor reading comes in | GPS feed, location sensor feed | two feeds |
| `tracking.Trains` | driving | call | the tracked trains of a region | monitoring, collision, console | several callers |
| `tracking.CheckReporting` | driving | call | a timer asks which trains have no fix within their interval | timer | a test drives it |
| `tracking.Store` | driven | call | keep tracked trains | core | a fake in tests |
| `tracking.Clock` | driven | call | the time now | core | a fake clock in tests |
| `tracking.Network` | driven | call | the trains known to the railway, from `railway.Network` | core | a fake in tests |
| `tracking.Events` | driven | event | `position.determined`, `position.lost` | collision, monitoring, routing | others react without calling back |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `feeds/gps` | `tracking.ReceiveReadings` | not chosen | Choices still open; OPEN-002 |
| `feeds/location-sensors` | `tracking.ReceiveReadings` | not chosen | Choices still open; OPEN-002, OPEN-006 |
| `api/tracking` | `tracking.Trains` | HTTP, FastAPI (stack default) |  |
| `timer/reporting` | `tracking.CheckReporting` | in-process scheduler |  |
| `store/postgres` | `tracking.Store` | Postgres (stack default) |  |
| `railway/client` | `tracking.Network` | HTTP to `api/railway` | |
| `clock/system` | `tracking.Clock` | the host clock, synchronised (mechanism: time) |  |
| `events/broker` | `tracking.Events` | not chosen | Choices still open |

## traffic-monitoring

**Kind:** supporting · **Built as:** its own service, `monitoring-service`, as a redundant pair

### Why this hexagon

One place for what a dispatcher sees and must act on (ontology: traffic-monitoring). A service of its own with the dispatcher console, because it reads every other hexagon's events and must answer an operator within 1 s (NFR-009) from its own read model.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| Alert | itself | RULE-008, RULE-009 | [Alert](../ontology/traffic-monitoring/alert.md) |

Domain services: none. Events it publishes: none: it consumes.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `monitoring.RegionPicture` | driving | call | every train in a region with its position, speed and route | console | console and tests |
| `monitoring.Alerts` | driving | call | the raised alerts of a region | console | console and tests |
| `monitoring.OnEvents` | driving | event | position, route, collision and health events come in | all other hexagons | events in |
| `monitoring.Store` | driven | call | keep alerts and the region read model | core | a fake in tests |
| `monitoring.ConsolePush` | driven | event | push a raised or cleared alert to the region's consoles | core | a fake in tests |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `console` | `monitoring.RegionPicture`, `monitoring.Alerts` | Next.js, Tailwind, TypeScript (stack default) | the dispatcher console, for every hexagon's screens |
| `api/monitoring` | `monitoring.RegionPicture`, `monitoring.Alerts` | HTTP and WebSocket, FastAPI (stack default) |  |
| `events/consumer` | `monitoring.OnEvents` | not chosen | Choices still open |
| `store/postgres` | `monitoring.Store` | Postgres (stack default) |  |
| `push/websocket` | `monitoring.ConsolePush` | WebSocket, FastAPI |  |

## collision-avoidance

**Kind:** core · **Built as:** its own service, `collision-service`, as a redundant pair

### Why this hexagon

The safety function must be small, separate and argued on its own (NFR-003); ERTMS/ETCS keeps supervision and intervention apart from routing (ontology: collision-avoidance). Its own service, run as a redundant pair, so nothing else's fault can stop it.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| ThreatenedCollision | its brake commands and stop orders | RULE-010, RULE-011, RULE-012 | [ThreatenedCollision](../ontology/collision-avoidance/threatened-collision.md) |

Domain services: `CollisionDetector`: checks each new position against the trains near it. Events it publishes: `collision.threatened`, `collision.resolved`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `collision.OnTrainMoved` | driving | event | `position.determined`, `position.lost` and `route.issued` come in | train-tracking, routing | events in |
| `collision.Intervene` | driving | call | a dispatcher orders a train to stop | console | console and tests |
| `collision.Store` | driven | call | keep threatened collisions | core | a fake in tests |
| `collision.Network` | driven | call | section geometry and each train's braking figures, from `railway.Network` | core | a fake in tests |
| `collision.TrainLink` | driven | call | send a brake command or a driver alert to a train | core | a fake in tests; the radio is not chosen |
| `collision.Events` | driven | event | `collision.threatened`, `collision.resolved` | monitoring | others react without calling back |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `events/consumer` | `collision.OnTrainMoved` | not chosen | Choices still open |
| `api/collision` | `collision.Intervene` | HTTP, FastAPI (stack default) |  |
| `store/postgres` | `collision.Store` | Postgres (stack default) |  |
| `railway/client` | `collision.Network` | HTTP to `api/railway`, cached (Tactics) |  |
| `radio/train` | `collision.TrainLink` | not chosen | Choices still open |
| `events/broker` | `collision.Events` | not chosen | Choices still open |

## train-health

**Kind:** supporting · **Built as:** its own service, `health-service`, as a redundant pair

### Why this hexagon

Readings, predictions and maintenance history are read together to judge a train's health (ontology: train-health). A service of its own: its reading volume is the largest (load.md) and it must not slow tracking or protection.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| FailurePrediction | itself | RULE-014 | — |
| MaintenanceRecord | itself, written once | RULE-015 | — |

Domain services: `FailurePredictor`: estimates likelihoods from readings, history and the route ahead. Events it publishes: `reading.out-of-range`, `failure.likely`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `health.ReceiveOnboardReadings` | driving | call | an onboard reading comes in | onboard feed | a feed and tests |
| `health.Onboard` | driving | call | the latest reading of each onboard system of a train | console | console and tests |
| `health.Maintenance` | driving | call | record a maintenance job; list a train's history | console | console and tests |
| `health.OnRouteIssued` | driving | event | `route.issued` comes in: the prediction horizon | routing | events in |
| `health.Store` | driven | call | keep readings, predictions and maintenance records | core | a fake in tests |
| `health.Network` | driven | call | trains and onboard systems, from `railway.Network` | core | a fake in tests |
| `health.Events` | driven | event | `reading.out-of-range`, `failure.likely` | monitoring | others react without calling back |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `feeds/onboard` | `health.ReceiveOnboardReadings` | not chosen | Choices still open; OPEN-011 |
| `api/health` | `health.Onboard`, `health.Maintenance` | HTTP, FastAPI (stack default) |  |
| `events/consumer` | `health.OnRouteIssued` | not chosen | Choices still open |
| `store/postgres` | `health.Store` | Postgres (stack default) |  |
| `railway/client` | `health.Network` | HTTP to `api/railway` |  |
| `events/broker` | `health.Events` | not chosen | Choices still open |

## payroll

Added by [CR-001](../changes/CR-001-payroll.md).

### Why this hexagon

Staff, hours and pay change together and are payroll's own words (ontology: payroll). A service of its own, in a zone
of its own, with its own store, sign-in realm and console: it shares nothing with the traffic hexagons, so its failure
or load cannot reach them (NFR-012, P6), and it can be built and go live before them (CTX-013, OPEN-025).

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| StaffMember | itself | — | — |
| WorkSpell | itself | — | [WorkSpell](../ontology/payroll/work-spell.md) |
| PayRun | its pay lines | RULE-016, RULE-017 | [PayRun](../ontology/payroll/pay-run.md) |

Domain services: `PayCalculator`: works out a pay line from a staff member's terms and closed spells (RULE-016); a
candidate to buy rather than build (OPEN-028). Events it publishes: none.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `payroll.WorkSpells` | driving | call | sign on, sign off, close a spell left open | payroll console | console and tests |
| `payroll.PayRuns` | driving | call | start, show, release and discard a pay run | payroll console | console and tests |
| `payroll.Store` | driven | call | keep staff members, work spells and pay runs | core | a fake in tests |
| `payroll.Clock` | driven | call | the time now, for signing on and off | core | a fake clock in tests |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `api/payroll` | `payroll.WorkSpells`, `payroll.PayRuns` | HTTP, FastAPI (stack default) | behind the payroll gateway, not the traffic gateway |
| `store/postgres` | `payroll.Store` | Postgres (stack default), its own database | |
| `clock/system` | `payroll.Clock` | the host clock, synchronised (mechanism: time) | |

## Choices still open

| Adapter | Hexagon | What must be chosen | Waits for | Decision |
|---|---|---|---|---|
| `events/broker`, `events/consumer` | all | the message broker: delivery at least once, order per train, redundant | nothing | /vbench:adr, not started |
| `radio/train` | routing, collision-avoidance, train-health | the radio link to trains and its message format | OPEN-006 (existing equipment), OPEN-001 (standards) | /vbench:adr, not started |
| `feeds/gps` | train-tracking | the GPS receivers and their feed | OPEN-002 | /vbench:adr, not started |
| `feeds/location-sensors` | train-tracking | which own sensors locate trains, and their feed | OPEN-002, OPEN-006 | /vbench:adr, not started |
| `feeds/onboard` | train-health | the onboard readings' format | OPEN-011, OPEN-006 | /vbench:adr, not started |
| `trackside/fault-feed`, `trackside/routes` | railway, routing | the trackside equipment's protocol | OPEN-006, OPEN-016 | /vbench:adr, not started |
| identity provider for `api/*` | all | sign-in for dispatchers, planners and engineers | OPEN-008 | /vbench:adr, not started |
| redundancy and fail-over | all | active-standby or active-active, and how a standby takes over | OPEN-009 | /vbench:adr, not started |
| `boundary/neighbour` | routing | the hand-over interface with neighbouring operators | OPEN-005 | /vbench:adr, not started |
| `PayCalculator` | payroll | build the pay calculation, or buy a payroll package fed with work spells | OPEN-028, OPEN-022 | /vbench:adr, not started |
| payroll zone | payroll | its own computers and network, or its own instances on the control sites' computers with no route to traffic | OPEN-026 | /vbench:adr, not started |
| crew sign-on point | payroll | where and on what crew sign on and off | OPEN-020 | /vbench:adr, not started |
## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Each context its own service, run as a redundant pair? | yes, for NFR-008 and separate safety | assumed: yes |
| 2026-12-26 | Use VBench's stack defaults (FastAPI, Postgres, Next.js) where nothing else is set? | yes | assumed: yes |
| 2026-12-26 | Record the open choices now with /vbench:adr? | not now: most wait on the customer's answers | assumed: not now; each stays in Choices still open |
| 2026-12-26 | Write philosophy, patterns and assessment pages? | no: they describe code, and there is none | assumed: no |
| 2026-12-26 | Payroll as a seventh service in a zone of its own, sharing no store, broker, gateway or sign-in realm with traffic (CR-001)? | yes, for NFR-012 | assumed: yes |
