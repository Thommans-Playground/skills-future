# Ontology

One name for each concept, and how they relate. The YAML in each file is the record. Everything here is a draft:
nobody has agreed it.

## Context map

Arrows run from upstream (who decides the model) to downstream (who uses it).

```mermaid
flowchart LR
  subgraph Ours["Train traffic management system"]
    RW["railway (supporting)"]
    RO["routing (core)"]
    TT["train-tracking (core)"]
    TM["traffic-monitoring (supporting)"]
    CA["collision-avoidance (core)"]
    TH["train-health (supporting)"]
    PY["payroll (generic, kept apart)"]
  end
  X1["NavstarGps"]:::ext
  X2["LocationSensor"]:::ext
  X3["OnboardComputer"]:::ext
  X4["TracksideEquipment"]:::ext
  X5["NeighbouringOperatorSystem"]:::ext
  RW -- "open host / published language" --> RO
  RW -- "conformist" --> TT
  RW -- "conformist" --> TH
  RO -- "customer-supplier" --> TT
  RO -- "customer-supplier" --> CA
  RO -- "customer-supplier" --> TM
  RO -- "customer-supplier" --> TH
  TT -- "customer-supplier" --> CA
  TT -- "customer-supplier" --> RO
  TT -- "customer-supplier" --> TM
  CA -- "customer-supplier" --> TM
  TH -- "customer-supplier" --> TM
  X1 -- "ACL" --> TT
  X2 -- "ACL" --> TT
  X3 -- "ACL" --> TH
  X4 -- "ACL" --> RW
  X5 -- "ACL" --> RO
  classDef ext stroke-dasharray: 4 3
```

| Upstream | Downstream | Kind | What flows | Where it is translated |
|---|---|---|---|---|
| railway | routing | open host / published language | regions, sections, trains; track-section.closed | — |
| railway | train-tracking | conformist | sections and trains | — |
| railway | train-health | conformist | trains and onboard systems | — |
| routing | train-tracking | customer-supplier | route.issued: the expected path | — |
| routing | collision-avoidance | customer-supplier | route.issued: the path ahead | — |
| routing | traffic-monitoring | customer-supplier | route.issued: planned positions | — |
| routing | train-health | customer-supplier | route.issued: where the route ends | — |
| train-tracking | collision-avoidance | customer-supplier | position.determined, position.lost | — |
| train-tracking | routing | customer-supplier | position.determined: a train has reached its destination | — |
| train-tracking | traffic-monitoring | customer-supplier | position.determined, position.lost | — |
| collision-avoidance | traffic-monitoring | customer-supplier | collision.threatened, collision.resolved | — |
| train-health | traffic-monitoring | customer-supplier | reading.out-of-range, failure.likely | — |
| NavstarGps (outside) | train-tracking | anti-corruption layer | satellite readings | an adapter in train-tracking, named by /vbench:architecture |
| LocationSensor (outside) | train-tracking | anti-corruption layer | location readings | an adapter in train-tracking, named by /vbench:architecture |
| OnboardComputer (outside) | train-health | anti-corruption layer | onboard readings | an adapter in train-health, named by /vbench:architecture |
| TracksideEquipment (outside) | railway | anti-corruption layer | section failures | an adapter in railway, named by /vbench:architecture |
| NeighbouringOperatorSystem (outside) | routing | anti-corruption layer | trains handed over at the boundary | an adapter in routing, named by /vbench:architecture |
| payroll | the six traffic contexts | separate ways | nothing: payroll shares no word, event or table with them (NFR-012, CR-001) | — |

One kind per edge, from the list in the VBench index template: customer-supplier, conformist, anti-corruption layer,
shared kernel, open host / published language, separate ways.

## Concepts

| Concept | Context | DDD type | Meaning |
|---|---|---|---|
| [Region](railway/region.md) | railway | aggregate-root | An area of the railway whose traffic one set of dispatchers runs and one traffic plan covers. |
| [TrackSection](railway/track-section.md) | railway | entity | A length of track between two points that one train at a time may be given. |
| [Train](railway/train.md) | railway | aggregate-root | A train the operator runs, known by its train number, carrying passengers or freight. |
| [OnboardSystem](railway/onboard-system.md) | railway | entity | A system on board a train whose readings are monitored, such as its brakes or traction (examples, assumed). |
| [OnboardComputer](railway/onboard-computer.md) | railway | external-system | The computer on board each train that receives routes and brake commands and sends position and onboard readings. |
| [TracksideEquipment](railway/trackside-equipment.md) | railway | external-system | Equipment along the track (switches, signals, location sensors) that receives routes and reports readings and failures. |
| [TrackSectionClosed](railway/track-section-closed.md) | railway | domain-event | A track section has become unavailable. |
| [TrafficPlan](routing/traffic-plan.md) | routing | aggregate-root | A region's plan of which trains run, on which paths and at what times, over a planning period. |
| [PlannedPath](routing/planned-path.md) | routing | entity | One train's planned path through a region in a traffic plan: the sections it is to use and when. |
| [Route](routing/route.md) | routing | aggregate-root | The track sections a train is given from its origin to its destination, with the time it is to enter each. |
| [RouteStep](routing/route-step.md) | routing | value-object | One track section of a route, with the time the train is to enter and leave it. |
| [SectionReservation](routing/section-reservation.md) | routing | aggregate-root | The times for which one track section is reserved, and for which train and route. |
| [Router](routing/router.md) | routing | domain-service | Draws up a route for a train from the network, the traffic plan and the reservations. |
| [RouteIssued](routing/route-issued.md) | routing | domain-event | A route has been approved and sent to its train. |
| [NeighbouringOperatorSystem](routing/neighbouring-operator-system.md) | routing | external-system | A neighbouring operator's traffic management system, which hands trains over at the boundary. |
| [TrackedTrain](train-tracking/tracked-train.md) | train-tracking | aggregate-root | A train as tracking knows it: its latest position and speed and whether it is tracked, degraded or lost. |
| [PositionFix](train-tracking/position-fix.md) | train-tracking | value-object | A train's position along the track and its speed at one moment, with the error estimated for each and the sources used. |
| [SensorReading](train-tracking/sensor-reading.md) | train-tracking | value-object | One raw reading from a GPS receiver or one of the system's own location sensors. |
| [PositionEstimator](train-tracking/position-estimator.md) | train-tracking | domain-service | Combines sensor readings into a position fix for a train. |
| [NavstarGps](train-tracking/navstar-gps.md) | train-tracking | external-system | The Navstar GPS satellite service, read through receivers on trains. |
| [LocationSensor](train-tracking/location-sensor.md) | train-tracking | external-system | One of the system's own sensors that locate a train: trackside detectors or onboard odometry (examples, assumed). |
| [PositionDetermined](train-tracking/position-determined.md) | train-tracking | domain-event | A new position fix has been determined for a train. |
| [PositionLost](train-tracking/position-lost.md) | train-tracking | domain-event | A train's position has not been determined within its reporting interval. |
| [Alert](traffic-monitoring/alert.md) | traffic-monitoring | aggregate-root | A warning shown to the dispatchers of a region that something about a train needs their attention. |
| [DeviationTolerance](traffic-monitoring/deviation-tolerance.md) | traffic-monitoring | value-object | How far a train may be from its route's planned position before the dispatcher is alerted, set per region. |
| [ThreatenedCollision](collision-avoidance/threatened-collision.md) | collision-avoidance | aggregate-root | Two trains whose positions, speeds and routes would bring them closer than their safe separation. |
| [SafeSeparation](collision-avoidance/safe-separation.md) | collision-avoidance | value-object | The least distance two trains must keep, from their speeds, braking and a safety margin. |
| [BrakeCommand](collision-avoidance/brake-command.md) | collision-avoidance | value-object | An order sent to a train's onboard computer to brake to a stop. |
| [StopOrder](collision-avoidance/stop-order.md) | collision-avoidance | value-object | A dispatcher's order that a train stop, given during a threatened collision. |
| [CollisionDetector](collision-avoidance/collision-detector.md) | collision-avoidance | domain-service | Checks each new position against the other trains near it and finds threatened collisions. |
| [CollisionThreatened](collision-avoidance/collision-threatened.md) | collision-avoidance | domain-event | A threatened collision has been detected. |
| [CollisionResolved](collision-avoidance/collision-resolved.md) | collision-avoidance | domain-event | A threatened collision has ended. |
| [OnboardReading](train-health/onboard-reading.md) | train-health | value-object | One reading of one onboard system of a train, at one moment. |
| [NormalRange](train-health/normal-range.md) | train-health | value-object | The values an onboard system's readings should stay between. |
| [FailurePrediction](train-health/failure-prediction.md) | train-health | aggregate-root | The estimated likelihood that one onboard system of a train fails before the train reaches the end of its route. |
| [FailureThreshold](train-health/failure-threshold.md) | train-health | value-object | The likelihood above which a predicted failure of a kind of onboard system is alerted. |
| [MaintenanceRecord](train-health/maintenance-record.md) | train-health | aggregate-root | A record of one maintenance job done on a train: the onboard system, the work, who did it and when. |
| [FailurePredictor](train-health/failure-predictor.md) | train-health | domain-service | Estimates failure likelihoods from readings, maintenance history and the route ahead. |
| [ReadingOutOfRange](train-health/reading-out-of-range.md) | train-health | domain-event | An onboard reading is outside its normal range. |
| [FailureLikely](train-health/failure-likely.md) | train-health | domain-event | A failure prediction has risen above its threshold. |
| [StaffMember](payroll/staff-member.md) | payroll | aggregate-root | A person the operator pays, known by their staff number: either train crew, paid by the hour, or other staff. |
| [WorkSpell](payroll/work-spell.md) | payroll | aggregate-root | One unbroken spell of work a train crew member actually did, from signing on to signing off. |
| [PayPeriod](payroll/pay-period.md) | payroll | value-object | The fourteen days, two pay weeks, that one pay run pays for. |
| [PayRun](payroll/pay-run.md) | payroll | aggregate-root | The working out of every staff member's pay for one pay period, held until a payroll officer releases it. |
| [PayLine](payroll/pay-line.md) | payroll | entity | One staff member's pay in one pay run: for train crew, their normal and overtime hours and the pay for each. |

## Events

| Event | Context that publishes | Consumers | What they do with it | Version | Delivery |
|---|---|---|---|---|---|
| `track-section.closed` ([TrackSectionClosed](railway/track-section-closed.md)) | railway | routing | propose a new route for each train whose issued route uses the section | 1 | at least once |
| `route.issued` ([RouteIssued](routing/route-issued.md)) | routing | train-tracking, collision-avoidance, traffic-monitoring, train-health | expect the train on its path; check separation ahead; check deviation; set the prediction horizon | 1 | at least once |
| `position.determined` ([PositionDetermined](train-tracking/position-determined.md)) | train-tracking | collision-avoidance, traffic-monitoring, routing | check separation; update the region's picture and check deviation; complete a route whose train has arrived | 1 | at least once |
| `position.lost` ([PositionLost](train-tracking/position-lost.md)) | train-tracking | collision-avoidance, traffic-monitoring | assume the worst position (RULE-012); raise a lost-position alert | 1 | at least once |
| `collision.threatened` ([CollisionThreatened](collision-avoidance/collision-threatened.md)) | collision-avoidance | traffic-monitoring | raise a collision alert in both regions | 1 | at least once |
| `collision.resolved` ([CollisionResolved](collision-avoidance/collision-resolved.md)) | collision-avoidance | traffic-monitoring | clear the collision alerts | 1 | at least once |
| `reading.out-of-range` ([ReadingOutOfRange](train-health/reading-out-of-range.md)) | train-health | traffic-monitoring | raise an out-of-range alert | 1 | at least once |
| `failure.likely` ([FailureLikely](train-health/failure-likely.md)) | train-health | traffic-monitoring | raise a likely-failure alert | 1 | at least once |

Each consumer must be safe to receive an event twice (at least once delivery).

## Rules

| Rule | Context | Statement |
|---|---|---|
| [RULE-001](routing/RULE-001-no-overlapping-reservations.md) | routing | A track section is never reserved for two trains for overlapping times, in a route or in an active traffic plan. |
| [RULE-002](routing/RULE-002-a-route-follows-its-plan.md) | routing | A route drawn for a train that has a planned path in its region's active traffic plan uses that path's sections in order. |
| [RULE-003](routing/RULE-003-only-approved-routes-are-sent.md) | routing | A route is sent to the train and trackside equipment only after a dispatcher approves it. |
| [RULE-004](routing/RULE-004-no-unavailable-section-in-a-route.md) | routing | A proposed or newly issued route includes no track section that is unavailable. |
| [RULE-005](train-tracking/RULE-005-degraded-without-gps.md) | train-tracking | A tracked train whose latest fix used no GPS reading is degraded, and is tracked again on its next fix that does. |
| [RULE-006](train-tracking/RULE-006-lost-after-the-reporting-interval.md) | train-tracking | A train with no fix within its reporting interval is lost. |
| [RULE-007](train-tracking/RULE-007-only-accurate-fixes-are-used.md) | train-tracking | A fix whose estimated position error exceeds 10 yards, or speed error 1.5 mph, is not used as the train's position. |
| [RULE-008](traffic-monitoring/RULE-008-alerts-go-to-the-train-s-region.md) | traffic-monitoring | Every alert about a train goes to the dispatchers of the region the train is in when it is raised; a collision alert goes to both trains' regions. |
| [RULE-009](traffic-monitoring/RULE-009-off-plan-beyond-the-tolerance.md) | traffic-monitoring | A train further from its route's planned position than its region's deviation tolerance raises an off-plan alert. |
| [RULE-010](collision-avoidance/RULE-010-safe-separation.md) | collision-avoidance | Two trains are in threatened collision when the distance between them along their routes is less than their safe separation. |
| [RULE-011](collision-avoidance/RULE-011-automatic-braking-stands.md) | collision-avoidance | A brake command sent for a threatened collision is not cancelled by anyone until the collision is resolved. |
| [RULE-012](collision-avoidance/RULE-012-a-lost-train-is-assumed-anywhere-it-could-be.md) | collision-avoidance | A lost train is treated as occupying every section it could have reached since its last fix, at its maximum speed. |
| [RULE-013](train-health/RULE-013-out-of-normal-range.md) | train-health | An onboard reading outside its onboard system's normal range raises an alert. |
| [RULE-014](train-health/RULE-014-likely-failure-above-the-threshold.md) | train-health | A failure prediction whose likelihood is above its kind's failure threshold raises an alert. |
| [RULE-015](train-health/RULE-015-maintenance-records-are-never-changed.md) | train-health | A maintenance record, once written, is never changed or removed; a correction is a new record that names the one it corrects. |
| [RULE-016](payroll/RULE-016-overtime-beyond-8-hours-a-day-or-40-a-week.md) | payroll | Of a train crew member's hours in closed work spells, those beyond 8 in a day, and then those beyond 40 of the remaining hours in a pay week, are overtime paid at 1.5 times their normal hourly rate; no hour is counted as overtime twice. |
| [RULE-017](payroll/RULE-017-one-pay-run-per-pay-period-each-person-once.md) | payroll | For each pay period there is at most one pay run that is not discarded, and it holds exactly one pay line for each staff member. |

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Six bounded contexts: railway, routing, train-tracking, traffic-monitoring, collision-avoidance, train-health? | yes | assumed: yes |
| 2026-12-26 | Reservations held per track section, apart from routes, so no two trains can take one section in one save? | yes | assumed: yes → RULE-001 |
| 2026-12-26 | One word for onboard systems and onboard equipment? | OnboardSystem, with equipment as an alias | assumed: OnboardSystem → FR-019 to FR-022 reworded |
| 2026-12-26 | Can one person hold two roles, or a dispatcher run two regions? | unknown: ask the customer | assumed: unknown → OPEN-008 |
| 2026-12-26 | Can a brake command be cancelled by a person? | no, not until the collision is resolved | assumed: no → RULE-011, OPEN-004 |
| 2026-12-26 | Web access to open the rail reference models? | turn it on | assumed: go on without it |
| 2026-12-26 | A seventh context, payroll, with no edge to the traffic contexts but separate ways (CR-001)? | yes | assumed: yes |
