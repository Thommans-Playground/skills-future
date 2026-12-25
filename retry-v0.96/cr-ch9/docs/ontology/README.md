# Ontology

One name for each concept, and how they relate. The YAML in each file is the record. Every concept, rule and context
here is a **draft**: no one has agreed them. Reference models used are listed, unverified, in
[domains](../references/domains.md).

## Context map

```mermaid
flowchart LR
  subgraph Ours["Train traffic management system"]
    PL["Planning (core)"]
    NW["Network (supporting)"]
    TR["Tracking (core)"]
    PR["Protection (core)"]
    TH["Train health (supporting)"]
    IX["Interchange (supporting)"]
    OP["Operations (generic)"]
    PY["Payroll (generic)"]
  end
  GPS["Navstar GPS"]:::ext
  WD["Wayside detectors"]:::ext
  IL["Interlockings"]:::ext
  OB["Onboard computers"]:::ext
  NB["Neighbour traffic systems"]:::ext
  BK["Bank"]:::ext
  GPS -- "fixes · ACL" --> TR
  WD -- "detections · ACL" --> TR
  OB -- "odometry, readings · ACL" --> TR
  OB -- "readings · ACL" --> TH
  IL -- "occupancy · ACL" --> NW
  NW -- "sections, control · customer-supplier" --> PL
  NW -- "control · conformist" --> PR
  TR -- "positions · customer-supplier" --> PR
  TR -- "positions · customer-supplier" --> TH
  TR -- "positions · customer-supplier" --> IX
  PL -- "routes · customer-supplier" --> PR
  PL -- "routes · customer-supplier" --> TH
  PL -- "routes · customer-supplier" --> IX
  NB -- "offers · ACL" --> IX
  TR -- "train identity · customer-supplier" --> PY
  PY -- "payments · ACL" --> BK
  classDef ext stroke-dasharray: 4 3
```

| Upstream | Downstream | Kind | What flows | Where it is translated |
|---|---|---|---|---|
| Navstar GPS | Tracking | anti-corruption layer | position fixes | tracking's GPS adapter |
| Wayside detectors | Tracking | anti-corruption layer | detections at known points | tracking's detector adapter |
| Onboard computers | Tracking | anti-corruption layer | odometry | tracking's onboard adapter |
| Onboard computers | Train health | anti-corruption layer | sensor readings | train health's sensor adapter |
| Interlockings | Network | anti-corruption layer | section occupancy, set confirmations | network's interlocking adapter |
| Network | Planning | customer-supplier | section state, region control | in-process query |
| Network | Protection | conformist | region control | in-process query |
| Tracking | Protection | customer-supplier | `PositionUpdated`, `TrainWentSilent` | events |
| Tracking | Train health | customer-supplier | `PositionUpdated` | events |
| Tracking | Interchange | customer-supplier | `PositionUpdated` | events |
| Planning | Protection | customer-supplier | `RouteIssued` | events |
| Planning | Train health | customer-supplier | routes ahead | query |
| Planning | Interchange | customer-supplier | routes reaching the boundary | query |
| Neighbour traffic systems | Interchange | anti-corruption layer | train offers and answers | interchange's neighbour adapter |
| Tracking | Payroll | customer-supplier | whether a train a crew member names is known | query; payroll never makes tracking wait (NFR-019) |
| Payroll | Bank | anti-corruption layer | payment instructions out, confirmations in | payroll's bank adapter |

Operations stands apart: it watches every node and depends on no rail context (separate ways). Payroll (CR-001) is
downstream of tracking only, and no rail context depends on it, so it can never slow or stop a safety function.

## Concepts

| Concept | Context | DDD type | Meaning |
|---|---|---|---|
| [TrafficPlan](planning/traffic-plan.md) | planning | aggregate-root | The services planned for one region over one period, which dispatchers draw train routes from once it is published. |
| [PlannedService](planning/planned-service.md) | planning | entity | One train service in a traffic plan: its origin, destination, stops and timetabled times, and the track sections it is expected to use. |
| [TrainRoute](planning/train-route.md) | planning | aggregate-root | The ordered track sections one train is to run over, from its origin to its destination or the region's boundary, with a planned time at each. |
| [RouteSection](planning/route-section.md) | planning | value-object | One track section of a route with the planned time window the train is to occupy it, and whether the interlocking has set it. |
| [TrafficPlanPublished](planning/traffic-plan-published.md) | planning | domain-event | A traffic plan was published for its region and period. |
| [RouteIssued](planning/route-issued.md) | planning | domain-event | A checked route was issued to a train. |
| [Region](network/region.md) | network | aggregate-root | An area of the network controlled by exactly one dispatcher at a time, and planned as a unit. |
| [TrackSection](network/track-section.md) | network | aggregate-root | A length of track between two boundaries that a train occupies as a unit, which can be in service or out of service. |
| [Interlocking](network/interlocking.md) | network | external-system | The existing wayside equipment that sets switches and signals safely and reports section occupancy; it stays the vital safety layer. |
| [ControlHandedOver](network/control-handed-over.md) | network | domain-event | Control of a region moved to another dispatcher. |
| [SectionClosed](network/section-closed.md) | network | domain-event | A track section was taken out of service. |
| [Train](tracking/train.md) | tracking | aggregate-root | One train running in the network, known by its identity and consist, whose current position the system keeps. |
| [TrainPosition](tracking/train-position.md) | tracking | value-object | Where a train is and how fast it goes at one moment, with its estimated accuracy and whether it is degraded. |
| [PositionFix](tracking/position-fix.md) | tracking | value-object | One raw position or distance from one source (GPS, odometry or a wayside detector), before fusion. |
| [NavstarGps](tracking/navstar-gps.md) | tracking | external-system | The satellite positioning service whose fixes the system uses but does not control. |
| [WaysideDetector](tracking/wayside-detector.md) | tracking | external-system | Existing track-side equipment that reports a train passing a known point. |
| [OnboardComputer](tracking/onboard-computer.md) | tracking | external-system | The existing computer on each train that reports odometry and sensor readings, shows routes, orders and alarms in the cab, and applies the brakes when commanded. |
| [PositionUpdated](tracking/position-updated.md) | tracking | domain-event | A train's fused position changed. |
| [TrainWentSilent](tracking/train-went-silent.md) | tracking | domain-event | No position arrived for a train within its staleness limit. |
| [Conflict](protection/conflict.md) | protection | aggregate-root | A predicted loss of safe separation between two trains within the look-ahead time, from first prediction until it clears. |
| [SafeSeparation](protection/safe-separation.md) | protection | value-object | The least distance two trains must keep: the following train's braking distance at its speed plus a safety margin. |
| [MovementOrder](protection/movement-order.md) | protection | aggregate-root | An instruction to one train to slow to a speed, stop or hold, given by a dispatcher or by the system's automatic stop, in force until a dispatcher releases it. |
| [ConflictPredicted](protection/conflict-predicted.md) | protection | domain-event | A loss of safe separation was predicted. |
| [StopCommanded](protection/stop-commanded.md) | protection | domain-event | The system commanded a train to brake to a stop. |
| [MonitoredUnit](train-health/monitored-unit.md) | train-health | aggregate-root | One piece of onboard equipment on a train whose sensors are read, such as a brake unit or a bearing, with its health and failure prediction. |
| [SensorReading](train-health/sensor-reading.md) | train-health | value-object | One value read from one sensor of a monitored unit at one moment. |
| [FailurePrediction](train-health/failure-prediction.md) | train-health | value-object | The likelihood that a unit fails before the end of its train's planned journey, worked out from its readings since its last maintenance and the route ahead. |
| [MaintenanceRecord](train-health/maintenance-record.md) | train-health | aggregate-root | An entry saying what maintenance was done on a unit of a train: the work, the parts replaced, who and when; never changed, only corrected by a later record. |
| [UnitAlarmRaised](train-health/unit-alarm-raised.md) | train-health | domain-event | A monitored unit's reading left its safe range. |
| [FailureRiskRaised](train-health/failure-risk-raised.md) | train-health | domain-event | A unit's likelihood of failing before the journey ends passed the threshold. |
| [MaintenanceRecorded](train-health/maintenance-recorded.md) | train-health | domain-event | Maintenance on a unit was recorded. |
| [TrainHandover](interchange/train-handover.md) | interchange | aggregate-root | The passing of one train between this network and a neighbouring operator's at a boundary point, from the offer until the train crosses. |
| [NeighbourTrafficSystem](interchange/neighbour-traffic-system.md) | interchange | external-system | A neighbouring operator's traffic management system at the network's boundary. |
| [Node](operations/node.md) | operations | aggregate-root | One computer running a capability, paired with a partner so that one is active and the other on standby. |
| [LogEntry](operations/log-entry.md) | operations | aggregate-root | One line of the record of what happened: a system event, an operator's action, or a safety event such as a warning, stop, order or release, with who and when; never changed or removed. |
| [Backup](operations/backup.md) | operations | aggregate-root | A copy, taken at one moment, of the plans, routes, maintenance records, log, crew duties, staff pay details and pay runs, from which they can be restored. |
| [NodeFailed](operations/node-failed.md) | operations | domain-event | A node stopped answering. |
| [StaffMember](payroll/staff-member.md) | payroll | aggregate-root | A person the operator pays, with the pay details payroll needs: whether they are train crew, their pay basis and rate, their bank account and their deductions. |
| [CrewDuty](payroll/crew-duty.md) | payroll | aggregate-root | One spell on duty by a train crew member, from signing on to signing off, with the trains they crewed; never changed, only corrected by a later duty. |
| [WorkedHours](payroll/worked-hours.md) | payroll | value-object | A train crew member's hours on duty for one day or one week, split into normal hours and overtime hours. |
| [PayPeriod](payroll/pay-period.md) | payroll | value-object | The two weeks a pay run covers, from its first day to its last, split into its two weeks for overtime. |
| [PayRun](payroll/pay-run.md) | payroll | aggregate-root | The pay of every member of staff for one pay period, worked out, checked and released by a payroll clerk, then paid by the bank; never changed once released. |
| [Payslip](payroll/payslip.md) | payroll | entity | One staff member's pay in one pay run: hours, overtime, gross pay, deductions, adjustments and net pay. |
| [Bank](payroll/bank.md) | payroll | external-system | The operator's bank, which pays staff from the payment instruction a released pay run sends and confirms when it has paid. |
| [PayRunReleased](payroll/pay-run-released.md) | payroll | domain-event | A payroll clerk released a pay run: its payments are to be sent to the bank and its payslips issued. |

## Events

| Event | Context that publishes | Consumers | What they do with it | Version | Delivery |
|---|---|---|---|---|---|
| `TrafficPlanPublished` | planning | display, dispatcher console | show the plan dispatchers now route from | 1 | at least once |
| `RouteIssued` | planning | protection, train-health, display | predict along the route; predict to the journey's end; draw it | 1 | at least once |
| `SectionClosed` | network | planning, display | list routes over it for the dispatcher; draw it | 1 | at least once |
| `ControlHandedOver` | network | display, protection | show the new controller; send warnings to them | 1 | at least once |
| `PositionUpdated` | tracking | protection, train-health, interchange, planning, display | predict conflicts; place the train on its route; detect the boundary point; complete routes; draw it | 1 | at least once |
| `TrainWentSilent` | tracking | protection, display | treat the train as filling its braking distance (RULE-006); warn | 1 | at least once |
| `ConflictPredicted` | protection | display, record | warn the dispatcher; keep the record | 1 | at least once |
| `StopCommanded` | protection | display, record | show the stopped train; keep the record | 1 | at least once |
| `UnitAlarmRaised` | train-health | display | show the alarm to the dispatcher | 1 | at least once |
| `FailureRiskRaised` | train-health | display, maintenance console | alert dispatcher and crew | 1 | at least once |
| `MaintenanceRecorded` | train-health | train-health prediction | restart the unit's prediction (RULE-010) | 1 | at least once |
| `NodeFailed` | operations | partner node, operator console | take over; alert the operator | 1 | at least once |
| `PayRunReleased` | payroll | payroll's bank sender, payslip issuer | send the payments once; issue the payslips | 1 | at least once |

Every consumer is safe to repeat: delivery is at least once.

## Rules

| Rule | Context | Statement |
|---|---|---|
| [RULE-001](planning/RULE-001-plan-services-do-not-overlap.md) | planning | No two services of a traffic plan claim the same track section in overlapping time windows when it is checked or published. |
| [RULE-002](planning/RULE-002-route-is-feasible.md) | planning | A route is issued only when each section connects to the next, is in service, and is claimed by no other route in an overlapping time window. |
| [RULE-003](planning/RULE-003-route-changes-on-acknowledgement.md) | planning | A route becomes active, and a changed route replaces the old one, only once the train engineer acknowledges it. |
| [RULE-004](network/RULE-004-one-controller-per-region.md) | network | Each region has exactly one controlling dispatcher at any time, and only that dispatcher may route, order or close track in it. |
| [RULE-005](tracking/RULE-005-position-degraded-beyond-accuracy.md) | tracking | A train position whose estimated accuracy is worse than 10 yards is marked degraded. |
| [RULE-006](protection/RULE-006-silent-train-fills-braking-distance.md) | protection | A train with no position within its staleness limit is treated as occupying its last known section plus its braking distance at its last speed. |
| [RULE-007](protection/RULE-007-keep-safe-separation.md) | protection | A conflict exists when two trains are predicted to come closer than the following train's braking distance plus the margin within the look-ahead time; a stop is commanded when braking must start. |
| [RULE-008](protection/RULE-008-release-by-controller-when-clear.md) | protection | An automatic stop or a manual order is released only by the region's controlling dispatcher, only when no conflict remains for the train, and never by the system itself. |
| [RULE-009](train-health/RULE-009-maintenance-records-append-only.md) | train-health | A maintenance record is never changed or removed; a correction is a new record that names the record it corrects. |
| [RULE-010](train-health/RULE-010-predict-from-last-maintenance.md) | train-health | A unit's failure prediction uses only its readings since its last maintenance record. |
| [RULE-011](protection/RULE-011-commands-are-authenticated.md) | protection | A command to a train or a wayside device, or an exchange with a neighbour, that fails its authentication or integrity check is refused and logged. |
| [RULE-012](network/RULE-012-closed-section-blocks-routes.md) | network | No route may be issued over a track section that is out of service. |
| [RULE-013](interchange/RULE-013-responsibility-moves-at-boundary.md) | interchange | Responsibility for a handed-over train moves to the receiving side only when it passes the boundary point after the handover was accepted. |
| [RULE-015](operations/RULE-015-log-is-append-only.md) | operations | No log entry is changed or removed once written. |
| [RULE-014](operations/RULE-014-standby-takes-over-without-loss.md) | operations | When an active node fails, its standby becomes active holding every position, route and order the failed node had accepted. |
| [RULE-016](payroll/RULE-016-overtime-after-8-hours-a-day-or-40-a-week.md) | payroll | A train crew member's hours on duty beyond 8 in a day are overtime; of the hours left, those beyond 40 in a week are overtime too; no hour is counted twice; a duty counts to the day it starts; overtime is paid at 1.5 times the normal rate. |
| [RULE-017](payroll/RULE-017-crew-duties-are-never-changed.md) | payroll | A crew duty is never changed or removed; a correction is a new duty, added by a payroll clerk with a reason, that names the duty it corrects. |
| [RULE-018](payroll/RULE-018-a-released-pay-run-is-never-changed.md) | payroll | A pay period has at most one released pay run; a released pay run and its payslips are never changed; pay found wrong later is corrected by an adjustment in a later pay run that names the run it corrects. |

## Roles and delegation

The people in the model are actors, not concepts (see [who may do what](../requirements/access.md)). How their counts
were settled:

| Question | Answer, as recorded |
|---|---|
| Can one person hold two roles? | yes: a dispatcher may also be a traffic planner (access.md) |
| Can one dispatcher control several regions? | yes: `Region.controller` is one dispatcher; a dispatcher controls 0..* regions |
| Can a region have more than one controller? | no: exactly one (RULE-004) |
| Can a dispatcher act for another? | only by handing over control, which the other accepts (Region lifecycle) |
| Can a dispatcher act for a train engineer? | open: OPEN-017 |
| Can a train have more than one active route? | no: one `Active` route; a changed route replaces it (RULE-003) |
| Can a movement order cover several trains? | no: one train per order; an automatic stop of two trains is two orders |
| Can a unit be on more than one train? | no at a time; its records follow it (MaintenanceRecord by unit) |
| Can a train engineer also be a train crew member? | yes: the engineer signs on duty as crew (assumed, CR-001) |
| Can a duty name several trains? | yes: 0..* trains, held by ID (assumed, CR-001) |
| Does the system know which crew is planned for a train? | no: crew rostering is out of scope (OPEN-020) |

## Asked

No one could be asked during this run: each question was settled with its recommended answer.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Seven bounded contexts: planning, network, tracking, protection, train health, interchange, operations? | yes | assumed: yes |
| 2026-12-25 | Is a train's route its own aggregate, apart from the traffic plan? | yes: routes live without a plan | assumed: yes |
| 2026-12-25 | Is region control (who controls it) part of Region? | yes | assumed: yes |
| 2026-12-25 | Can one person be both dispatcher and traffic planner? | yes | assumed: yes |
| 2026-12-25 | Can a dispatcher control several regions? | yes | assumed: yes |
| 2026-12-25 | Can a dispatcher act for a train engineer? | not settled | assumed: open → OPEN-017 |
| 2026-12-25 | Does the system release a stop itself when the conflict clears? | no: only the dispatcher (RULE-008) | assumed: no |
| 2026-12-25 | Is a maintenance record ever changed? | no: corrected by a new record (RULE-009) | assumed: no |
| 2026-12-25 | Approve the ontology? | yes | not asked: left as draft |
| 2026-12-25 | CR-001: a payroll context, generic, downstream of tracking only? | yes | assumed: yes |
| 2026-12-25 | CR-001: add crews to PlannedService, as the change request assumes they are known? | no: rostering is out of scope; duties come from sign-on | assumed: no → OPEN-020 |
| 2026-12-25 | CR-001: Backup covers the payroll store? | yes | assumed: yes → FR-053 |
