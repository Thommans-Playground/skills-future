---
uid: 01a2ac40-fd30-707b-a9c9-3ac279689214
type: architecture
updated: 2026-12-25
status: draft
---

# Hexagons: one per bounded context

Each of the eight bounded contexts in the [ontology](../ontology/README.md) is a hexagon: a core with its rules, the
ports the core owns, and an adapter at the edge for each device, console and neighbour. Each hexagon is its own
service, run as an active and standby pair (FR-039), so that every capability survives one node's failure (NFR-011).
No adapter technology is chosen yet: see Choices still open.

## Context map as ports and adapters

| From | To | Relationship (from the ontology) | Port, owned by | Adapter | Why |
|---|---|---|---|---|---|
| Planning | Network | customer-supplier | `network.Sections`, `network.Control`, network | in-process call through the port, or a remote call when deployed apart | routes need section state and control |
| Protection | Network | conformist | `network.Control`, network | remote call | protection takes network's control model as it is |
| Tracking | Network | conformist | `network.Sections`, network | remote call | positions are placed on network's sections |
| Protection | Tracking | customer-supplier | `protection.Predict` (event), protection | `messaging` | positions drive prediction |
| Train health | Tracking | customer-supplier | `health.Predict` (event), train-health | `messaging` |  |
| Interchange | Tracking | customer-supplier | `interchange.BoundaryWatch` (event), interchange | `messaging` |  |
| Protection | Planning | customer-supplier | `protection.Predict` (event), protection | `messaging` | issued routes say where trains will go |
| Train health | Planning | customer-supplier | `planning.Routes`, planning | remote call | the route ahead for prediction |
| Interchange | Planning | customer-supplier | `planning.Routes`, planning | remote call | routes reaching the boundary |
| Tracking | Navstar GPS | anti-corruption layer | `tracking.ReportFix`, tracking | `gps-receiver` | GPS's model kept out |
| Tracking | Wayside detectors | anti-corruption layer | `tracking.ReportFix`, tracking | `detector-link` |  |
| Tracking, train health, planning, protection | Onboard computers | anti-corruption layer | `tracking.ReportFix`, `health.ReportReading`, `planning.Onboard`, `protection.Onboard` | `onboard-link` | one adapter for the existing onboard protocol |
| Network, planning | Interlockings | anti-corruption layer | `network.ReportOccupancy`, `planning.Interlocking` | `interlocking-link` | existing equipment stays the safety authority |
| Interchange | Neighbour traffic systems | anti-corruption layer | `interchange.Neighbour`, `interchange.NeighbourInbox` | `neighbour-link` | one per neighbour |
| Payroll | Tracking | customer-supplier | `tracking.Positions`, tracking | `tracking-client`: remote call with a short timeout and a rate limit; on no answer the duty is kept and flagged | check a named train is known, never making tracking wait (NFR-019) |
| Payroll | Bank | anti-corruption layer | `payroll.Bank`, `payroll.BankInbox`, payroll | `bank-link` | the bank's format kept out of the core |
| Every hexagon | Operations | open host | `operations.Log`, `operations.Heartbeat`, operations | remote call | one log and one health feed for all |

## Shared mechanisms

What many use cases need done the same way, decided once (Booch's mechanisms). The Use cases column is filled by
`/vbench:usecase` as each use case cites a mechanism.

| Mechanism | Broad (analysis) | How (design) | Lives in | Hexagons | Use cases |
|---|---|---|---|---|---|
| messaging | Hexagons on different computers tell each other what happened by events, and ask each other by calls; a consumer may see an event twice and is safe to repeat. | Publish-subscribe on an off-the-shelf middleware built on an existing standard (CTX-011), not chosen yet: see Choices still open. Each hexagon has its `<context>.Events` port; consumers keep the last event ID they handled. | port `<context>.Events` in each hexagon; adapter `messaging` | all | UC-001, UC-003, UC-004, UC-006, UC-007, UC-008, UC-011, UC-012, UC-014, UC-016 |
| keeping | Each aggregate is kept whole in its own service's store and survives a restart and a node failure. | One store per service, written in one transaction per aggregate and replicated to the standby before the change is acknowledged (RULE-014). Store product not chosen. | port `<context>.<Root>Store`; adapter `store` | all | UC-001, UC-003, UC-004, UC-005, UC-006, UC-007, UC-008, UC-009, UC-010, UC-011, UC-012, UC-013, UC-014, UC-015, UC-016 |
| redundancy | Every service runs on an active node and a standby node; the standby takes over with every accepted change (FR-039). | Heartbeats to `operations.Heartbeat`; synchronous replication of each committed transaction; the standby promotes itself when heartbeats stop for the failover time (NFR-007). | core policy in operations; adapter `node-agent` in every service | all | UC-001, UC-008, UC-014 |
| the time | Every reading, position, order and log entry carries the time it happened, from one clock. | A `Clock` port per hexagon; the adapter reads time synchronised to GPS time, with a free-running fallback when GPS is lost. | port `Clock`; adapter `gps-time` | all | UC-001, UC-012, UC-015 |
| region control | Only the dispatcher controlling a region may route, order, close track or accept a train in it (RULE-004, FR-023). | `Region.isControlledBy(dispatcher)` in network; other hexagons ask through `network.Control` before acting. | core policy in network; port `network.Control` | planning, network, protection, interchange | UC-002, UC-004, UC-005, UC-006, UC-008, UC-009, UC-010, UC-013 |
| refusals | A refused action changes nothing and tells the person why, in words they can act on. | A `Refused(code, message)` result from the core; each console shows the message; codes are listed per service in its API page. | core policy; console adapters | all | UC-002, UC-003, UC-004, UC-005, UC-006, UC-007, UC-009, UC-010, UC-012, UC-013, UC-014, UC-015, UC-016 |
| two edits at once | When two people change the same record at once, the second is refused, not merged. | A version number on each aggregate; a save with a stale version is refused with `<root>.changed-meanwhile`. | core policy; store adapter | planning, network, train-health | UC-003, UC-005 |
| command authentication | A command to a train or a wayside device, or an exchange with a neighbour, is authenticated and protected against change; a failed check is refused and logged (RULE-011, NFR-017). | Each outbound device and neighbour adapter signs what it sends and verifies what it receives; keys per device. Scheme not chosen. | adapters `onboard-link`, `interlocking-link`, `neighbour-link` | planning, tracking, protection, train-health, interchange | UC-001, UC-004, UC-008, UC-009, UC-013 |
| the log | Every operator action and every safety event is written once to the log with who, what and when (FR-030, FR-044, RULE-015). | An `operations.Log` port offered by operations to every hexagon; append-only store; entries are never updated. | port `operations.Log`, owned by operations | all | UC-003, UC-006, UC-007, UC-008, UC-009, UC-010, UC-013, UC-014, UC-015, UC-016 |
| device acquisition | Readings from devices (GPS, detectors, odometry, onboard sensors) are read at each device's rate and turned into the system's words with their time and accuracy. | One driven adapter per device type (NFR-015, NFR-016), calling a driving event port: `tracking.ReportFix`, `health.ReportReading`, `network.ReportOccupancy`. | device adapters; driving event ports | tracking, train-health, network | UC-001, UC-011 |
| live display | Each console shows what changed within the display's freshness (NFR-003, NFR-014) without asking the core again for every change. | Consoles subscribe to the events in the ontology's Events table and draw from them; a console asks a query port only when it opens. Graphics product not chosen (CTX-011). | driving adapters: dispatcher, planner, maintenance and operator consoles | all | UC-002, UC-011 |

## Planning

**Kind:** core · **Built as:** its own service, `planning`, an active and standby pair

### Why this hexagon

Plans and routes are the planners' and dispatchers' words for intent, change together and are checked against each other (RULE-001, RULE-002). A service of its own: planners and dispatchers sit in control centres apart from the train-facing services, and its load is human-paced.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| TrafficPlan | its planned services | RULE-001 | [TrafficPlan](../ontology/planning/traffic-plan.md#lifecycle) |
| TrainRoute | its route sections | RULE-002, RULE-003, RULE-012 | [TrainRoute](../ontology/planning/train-route.md#lifecycle) |

Domain services: `RouteChecker`: decides whether a route is feasible against section state and other routes' claims (RULE-002). Events it publishes: `TrafficPlanPublished`, `RouteIssued`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `planning.PlanTraffic` | driving | call | build, check, publish, withdraw and copy a traffic plan | planner console | two callers later: console and a batch import (CTX-012) |
| `planning.RouteTrain` | driving | call | draw up, submit, change and cancel a route; acknowledge a route | dispatcher console, cab adapter | two callers: console and cab |
| `planning.Routes` | driving | call | the active route of a train, and routes reaching a boundary | train-health, interchange | other contexts read routes |
| `planning.TrainProgress` | driving | event | consumes `PositionUpdated` and `SectionClosed` | messaging | positions complete routes; closures list routes |
| `planning.PlanStore` | driven | call | keep traffic plans | core | a fake in tests |
| `planning.RouteStore` | driven | call | keep routes | core | a fake in tests |
| `planning.Onboard` | driven | call | send a route to a train's cab | core | device protocol behind it |
| `planning.Interlocking` | driven | call | ask the interlocking to set sections, hear its confirmation | core | existing equipment (CTX-004) |
| `network.Sections` | driven | call | section state and connections, owned by network | core | customer-supplier |
| `network.Control` | driven | call | who controls a region, owned by network | core | customer-supplier |
| `planning.Events` | driven | event | publish `TrafficPlanPublished`, `RouteIssued` | core | messaging |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `console/planner` | `planning.PlanTraffic` | not chosen | graphics standard (CTX-011) |
| `console/dispatcher` | `planning.RouteTrain` | not chosen |  |
| `cab/route-ack` | `planning.RouteTrain` | existing onboard computer protocol | in `onboard-link` |
| `store` | `planning.PlanStore`, `planning.RouteStore` | not chosen | replicated to standby |
| `onboard-link` | `planning.Onboard` | existing onboard protocol, authenticated | command authentication |
| `interlocking-link` | `planning.Interlocking` | existing interlocking protocol (EULYNX: unverified) | command authentication |
| `messaging` | `planning.Events`, `planning.TrainProgress` | not chosen |  |
| `network-client` | `network.Sections`, `network.Control` | remote call (not chosen) |  |

## Network

**Kind:** supporting · **Built as:** its own service, `network`, an active and standby pair

### Why this hexagon

The fixed network and who controls each region change slowly and are read by every other hexagon; a topology model keeps them apart from train running (RailTopoModel: unverified). A small service of its own so every other service can ask it, and it can be paired like the rest.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| Region | its controller and a pending handover | RULE-004 | [Region](../ontology/network/region.md#lifecycle) |
| TrackSection | its service state and reason | RULE-012 | [TrackSection](../ontology/network/track-section.md#lifecycle) |

Domain services: none Events it publishes: `SectionClosed`, `ControlHandedOver`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `network.ManageTrack` | driving | call | take a section out of service and back | dispatcher console | one caller now; a call keeps it testable |
| `network.HandOverControl` | driving | call | offer, accept, decline or take back a region's control | dispatcher console |  |
| `network.Sections` | driving | call | section state and connections | planning, tracking, protection | many readers |
| `network.Control` | driving | call | who controls a region; is this dispatcher in control | planning, protection, interchange | many readers |
| `network.ReportOccupancy` | driving | event | occupancy and set confirmations from interlockings | interlocking adapter | device acquisition |
| `network.SectionStore` | driven | call | keep track sections | core | a fake in tests |
| `network.RegionStore` | driven | call | keep regions | core | a fake in tests |
| `network.Events` | driven | event | publish `SectionClosed`, `ControlHandedOver` | core | messaging |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `console/dispatcher` | `network.ManageTrack`, `network.HandOverControl` | not chosen |  |
| `interlocking-link` | `network.ReportOccupancy` | existing interlocking protocol | read side |
| `store` | `network.SectionStore`, `network.RegionStore` | not chosen |  |
| `messaging` | `network.Events` | not chosen |  |

## Tracking

**Kind:** core · **Built as:** its own service, `tracking`, an active and standby pair

### Why this hexagon

Positions change many times a second and everyone reads them; keeping the fusion apart lets new sensors arrive by adding an adapter (NFR-016). Its own service: it has the strictest time budget (NFR-002) and the most device links.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| Train | its latest position and reporting state | RULE-005 | [Train](../ontology/tracking/train.md#lifecycle) |

Domain services: `PositionFusion`: combines the latest fixes from GPS, odometry and detectors into one `TrainPosition` with its accuracy (RULE-005). Events it publishes: `PositionUpdated`, `TrainWentSilent`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `tracking.ReportFix` | driving | event | a raw fix from GPS, odometry or a detector | device adapters | one port, three device kinds behind it |
| `tracking.Positions` | driving | call | the current position of a train, or of every train in a region | consoles, interchange, payroll (rate-limited) | many readers |
| `tracking.Watchdog` | driving | event | a timer tick to find trains past their staleness limit | timer | a fake clock in tests |
| `tracking.TrainStore` | driven | call | keep trains and their latest position | core | a fake in tests |
| `network.Sections` | driven | call | place a position on a section | core | customer-supplier |
| `Clock` | driven | call | the time | core | a fake in tests |
| `tracking.Events` | driven | event | publish `PositionUpdated`, `TrainWentSilent` | core | messaging |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `gps-receiver` | `tracking.ReportFix` | GPS receiver over an existing sensor standard; product not chosen | Navstar GPS |
| `detector-link` | `tracking.ReportFix` | existing wayside detector protocol |  |
| `onboard-link` | `tracking.ReportFix` | existing onboard protocol, authenticated | odometry |
| `timer` | `tracking.Watchdog` | the runtime's timer |  |
| `store` | `tracking.TrainStore` | not chosen | in memory with replication; latest only |
| `gps-time` | `Clock` | GPS time |  |
| `messaging` | `tracking.Events` | not chosen |  |
| `network-client` | `network.Sections` | remote call (not chosen) |  |

## Protection

**Kind:** core · **Built as:** its own service, `protection`, an active and standby pair

### Why this hexagon

Safety logic changes under its own standard and proof (NFR-009); a hexagon and service of its own keeps the safety case to the least code. It owns conflicts and orders, which must change together with the decision to stop a train.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| Conflict | its warnings and the stop it caused | RULE-006, RULE-007 | [Conflict](../ontology/protection/conflict.md#lifecycle) |
| MovementOrder | its kind and status | RULE-008, RULE-011 | [MovementOrder](../ontology/protection/movement-order.md#lifecycle) |

Domain services: `ConflictPredictor`: for each pair of trains on the same or converging track, projects their movement over the look-ahead time against their `SafeSeparation` (RULE-006, RULE-007). Events it publishes: `ConflictPredicted`, `StopCommanded`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `protection.OrderTrain` | driving | call | order slow, stop or hold; release; acknowledge an order | dispatcher console, cab adapter | two callers |
| `protection.Predict` | driving | event | consumes `PositionUpdated`, `TrainWentSilent`, `RouteIssued`; runs a prediction cycle | messaging | events drive the cycle |
| `protection.ConflictStore` | driven | call | keep conflicts | core | a fake in tests |
| `protection.OrderStore` | driven | call | keep orders | core | a fake in tests |
| `protection.Onboard` | driven | call | warn a cab; send an order; command a brake to stop | core | device protocol behind it |
| `network.Control` | driven | call | who controls a train's region | core | customer-supplier |
| `operations.Log` | driven | call | write each warning, stop, order and release | core | the log |
| `protection.Events` | driven | event | publish `ConflictPredicted`, `StopCommanded` | core | messaging |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `console/dispatcher` | `protection.OrderTrain` | not chosen |  |
| `cab/order-ack` | `protection.OrderTrain` | existing onboard protocol | in `onboard-link` |
| `onboard-link` | `protection.Onboard` | existing onboard protocol, authenticated | command authentication |
| `store` | `protection.ConflictStore`, `protection.OrderStore` | not chosen |  |
| `messaging` | `protection.Events`, `protection.Predict` | not chosen |  |
| `network-client` | `network.Control` | remote call (not chosen) |  |
| `log-client` | `operations.Log` | remote call (not chosen) |  |

## Train health

**Kind:** supporting · **Built as:** its own service, `train-health`, an active and standby pair

### Why this hexagon

Condition monitoring and maintenance share a unit's history (ISO 13374: unverified) and change with the fleet, not with traffic. Its own service: its load follows sensor rates, and maintenance crews work at depots.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| MonitoredUnit | its readings, alarm state and prediction | RULE-010 | [MonitoredUnit](../ontology/train-health/monitored-unit.md#lifecycle) |
| MaintenanceRecord | nothing else: one record | RULE-009 | [MaintenanceRecord](../ontology/train-health/maintenance-record.md#lifecycle) |

Domain services: `FailurePredictor`: works out a unit's likelihood of failing before the end of the journey, from its readings since its last maintenance and the route ahead (RULE-010). Events it publishes: `UnitAlarmRaised`, `FailureRiskRaised`, `MaintenanceRecorded`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `health.ReportReading` | driving | event | a sensor reading from a train | sensor adapter | device acquisition |
| `health.RecordMaintenance` | driving | call | record or correct maintenance | maintenance console |  |
| `health.History` | driving | call | a train's maintenance history with its alarms | maintenance and dispatcher consoles, cab |  |
| `health.Predict` | driving | event | consumes `RouteIssued`, `PositionUpdated` and a timer; re-predicts | messaging, timer |  |
| `health.UnitStore` | driven | call | keep units with their readings | core | a fake in tests |
| `health.RecordStore` | driven | call | keep maintenance records | core | a fake in tests |
| `health.Cab` | driven | call | sound an alarm in the cab | core | device protocol behind it |
| `planning.Routes` | driven | call | the route ahead | core | customer-supplier |
| `health.Events` | driven | event | publish `UnitAlarmRaised`, `FailureRiskRaised`, `MaintenanceRecorded` | core | messaging |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `onboard-link` | `health.ReportReading`, `health.Cab` | existing onboard protocol, authenticated |  |
| `console/maintenance` | `health.RecordMaintenance`, `health.History` | not chosen |  |
| `store` | `health.UnitStore`, `health.RecordStore` | not chosen |  |
| `messaging` | `health.Events`, `health.Predict` | not chosen |  |
| `planning-client` | `planning.Routes` | remote call (not chosen) |  |

## Interchange

**Kind:** supporting · **Built as:** its own service, `interchange`, an active and standby pair

### Why this hexagon

Neighbours' models differ and change on their own; this hexagon is the anti-corruption layer that keeps them out of the core (TAF/TAP TSI: unverified). Its own service, at the boundary zone.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| TrainHandover | its offers and answers | RULE-013 | [TrainHandover](../ontology/interchange/train-handover.md#lifecycle) |

Domain services: none Events it publishes: none yet (responsibility moving is recorded in the log).

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `interchange.Handover` | driving | call | accept or refuse an incoming offer | dispatcher console |  |
| `interchange.NeighbourInbox` | driving | event | offers and answers from a neighbour | neighbour adapter |  |
| `interchange.BoundaryWatch` | driving | event | consumes `PositionUpdated` and routes reaching the boundary | messaging |  |
| `interchange.HandoverStore` | driven | call | keep handovers | core | a fake in tests |
| `interchange.Neighbour` | driven | call | send offers and answers to a neighbour | core | one adapter per neighbour (OPEN-008) |
| `planning.Routes` | driven | call | routes reaching the boundary | core | customer-supplier |
| `network.Control` | driven | call | who controls the entry region | core | customer-supplier |
| `operations.Log` | driven | call | record the moment responsibility moves | core | the log |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `console/dispatcher` | `interchange.Handover` | not chosen |  |
| `neighbour-link` | `interchange.Neighbour`, `interchange.NeighbourInbox` | not chosen (OPEN-008) | command authentication |
| `store` | `interchange.HandoverStore` | not chosen |  |
| `messaging` | `interchange.BoundaryWatch` | not chosen |  |
| `planning-client` | `planning.Routes` | remote call (not chosen) |  |
| `network-client` | `network.Control` | remote call (not chosen) |  |
| `log-client` | `operations.Log` | remote call (not chosen) |  |

## Operations

**Kind:** generic · **Built as:** its own service, `operations`, an active and standby pair

### Why this hexagon

Generic to any distributed system: nodes, failover, backups and the log carry no rail word. Its own service, itself paired, so it can watch the others.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| Node | its state and role | RULE-014 | [Node](../ontology/operations/node.md#lifecycle) |
| LogEntry | nothing else: one entry | RULE-015 | none |
| Backup | nothing else |  | none |

Domain services: `FailoverPolicy`: decides which node of a pair is active from their heartbeats (RULE-014). Events it publishes: `NodeFailed`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `operations.NodeHealth` | driving | call | node and link states; take a standby out and back | operator console |  |
| `operations.Heartbeat` | driving | event | heartbeats from every node | node agents |  |
| `operations.Restore` | driving | call | take and restore backups | operator console |  |
| `operations.Log` | driving | call | write and read log entries | every hexagon, operator console | offered to all |
| `operations.NodeStore` | driven | call | keep nodes | core | a fake in tests |
| `operations.LogStore` | driven | call | keep log entries, append only | core | a fake in tests |
| `operations.BackupStore` | driven | call | keep backups off the node pair | core | a fake in tests |
| `operations.Alerts` | driven | call | alert the system operator | core | console or pager |
| `operations.Events` | driven | event | publish `NodeFailed` | core | messaging |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `console/operator` | `operations.NodeHealth`, `operations.Restore`, `operations.Log` | not chosen |  |
| `node-agent` | `operations.Heartbeat` | runs on every node | redundancy |
| `store` | `operations.NodeStore`, `operations.LogStore` | not chosen | append only for the log |
| `backup-store` | `operations.BackupStore` | not chosen | off the pair |
| `alerts` | `operations.Alerts` | not chosen |  |
| `messaging` | `operations.Events` | not chosen |  |

## Payroll

**Kind:** generic · **Built as:** its own service, `payroll`, an active and standby pair in the office zone, on nodes
shared with no rail service (CR-001)

### Why this hexagon

Payroll is generic to any employer and changes with employment and tax law, not with traffic (payroll packages draw
the same line: unverified). Its own service, in its own zone: a pay run's load and any payroll failure must never reach
a safety function (NFR-019). No rail hexagon calls it; it reads one call from tracking and never waits on it.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| StaffMember | its pay details | | [StaffMember](../ontology/payroll/staff-member.md#lifecycle) |
| CrewDuty | its flags; a correction and the duty it corrects | RULE-017 | [CrewDuty](../ontology/payroll/crew-duty.md#lifecycle) |
| PayRun | its payslips | RULE-016, RULE-018 | [PayRun](../ontology/payroll/pay-run.md#lifecycle) |

Domain services: `HoursCalculator`: splits a crew member's duties into normal and overtime hours by day and week
(RULE-016); `PayCalculator`: works out each payslip from hours or salary, rate and deductions. Events it publishes:
`PayRunReleased`.

Isolation (NFR-019): the payroll store, nodes and messaging topic are its own; `tracking-client` calls
`tracking.Positions` with a 200 ms timeout and at most 10 calls a second (assumed), and on no answer keeps the duty
flagged `train-not-checked`; a pay run is computed in batches on payroll's nodes only.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `payroll.Duty` | driving | call | sign on and off; correct or add a duty; show duties | crew terminal, payroll console |  |
| `payroll.DutyWatch` | driving | event | a timer tick to flag duties open past the limit | timer | a fake clock in tests |
| `payroll.Staff` | driving | call | keep staff pay details | payroll console |  |
| `payroll.PayRuns` | driving | call | start, check and release a pay run; add an adjustment | payroll console |  |
| `payroll.BankInbox` | driving | event | the bank's confirmation of a pay run | bank adapter | the bank's format behind it |
| `payroll.StaffStore` | driven | call | keep staff members | core | a fake in tests |
| `payroll.DutyStore` | driven | call | keep duties | core | a fake in tests |
| `payroll.PayRunStore` | driven | call | keep pay runs with their payslips | core | a fake in tests |
| `payroll.Bank` | driven | call | send a released pay run's payments, by pay run ID | core | the bank's format behind it |
| `payroll.Payslips` | driven | call | issue payslips | core | delivery not chosen (OPEN-023) |
| `tracking.Positions` | driven | call | whether a train is known | core | customer-supplier |
| `Clock` | driven | call | the time | core | a fake in tests |
| `payroll.Events` | driven | event | publish `PayRunReleased` | core | messaging |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `console/crew` | `payroll.Duty` | not chosen | crew terminals at depots and stations |
| `console/payroll` | `payroll.Duty`, `payroll.Staff`, `payroll.PayRuns` | not chosen | office zone |
| `timer` | `payroll.DutyWatch` | the runtime's timer |  |
| `store` | `payroll.StaffStore`, `payroll.DutyStore`, `payroll.PayRunStore` | not chosen | its own store; bank accounts encrypted (NFR-021) |
| `bank-link` | `payroll.Bank`, `payroll.BankInbox` | not chosen (OPEN-023) | authenticated with the bank's key |
| `payslip-out` | `payroll.Payslips` | not chosen (OPEN-023) |  |
| `tracking-client` | `tracking.Positions` | remote call (not chosen) | timeout and rate limit (NFR-019) |
| `gps-time` | `Clock` | GPS time |  |
| `messaging` | `payroll.Events` | not chosen | its own topic |

## Choices still open

No adapter's technology is chosen. `/vbench:build-plan` will not plan a real adapter listed here until its decision is accepted.

| Adapter | Hexagon | What must be chosen | Waits for | Decision |
|---|---|---|---|---|
| `messaging` | all | the publish-subscribe middleware | OPEN-004 (redundancy with off-the-shelf parts) | /vbench:adr, not started |
| `store` | all | the store product, and how it replicates to the standby | OPEN-004 | /vbench:adr, not started |
| `console/*` | all | the graphics product for the consoles | nothing | /vbench:adr, not started |
| `gps-receiver` | tracking | the GPS receiver and its interface | OPEN-010 | /vbench:adr, not started |
| `onboard-link` | tracking, planning, protection, train-health | the radio link and the existing onboard protocol | OPEN-005 | /vbench:adr, not started |
| `interlocking-link` | network, planning | the existing interlocking protocol and what it accepts | OPEN-003, OPEN-005 | /vbench:adr, not started |
| `detector-link` | tracking | the existing detectors' protocol | OPEN-005 | /vbench:adr, not started |
| `neighbour-link` | interchange | the exchange format with each neighbour | OPEN-008 | /vbench:adr, not started |
| command authentication scheme | all device and neighbour adapters | how commands are signed and keys handed out | OPEN-001 | /vbench:adr, not started |
| `backup-store`, `alerts` | operations | where backups go; how the operator is alerted | OPEN-016 | /vbench:adr, not started |
| `network-client`, `planning-client`, `log-client` | all callers | the remote-call technology between services | OPEN-004 | /vbench:adr, not started |
| `node-agent`, `gps-time` | all | how heartbeats are sent and fenced; the time source and its fallback | OPEN-004, OPEN-010 | /vbench:adr, not started |
| `bank-link`, `payslip-out` | payroll | the bank, its payment format and cut-off; how payslips reach staff | OPEN-023 | /vbench:adr, not started |
| `console/crew`, `console/payroll` | payroll | the crew terminals and the payroll console | console/* | /vbench:adr, not started |
| payroll inside or beside the system | payroll | build the payroll hexagon, or buy an off-the-shelf payroll fed with duties | OPEN-019 | /vbench:adr, not started |

## Asked

No one could be asked during this run: each question was settled with its recommended answer.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Each context its own service, or several in one? | its own service, each a pair | assumed: its own service |
| 2026-12-25 | Redundancy as active and standby pairs? | yes | assumed: yes |
| 2026-12-25 | Record the open technology choices with /vbench:adr now? | later: they wait for the customer's off-the-shelf choices | assumed: later, kept in Choices still open |
| 2026-12-25 | Approve the hexagons and shared mechanisms? | yes | not asked: left as draft |
| 2026-12-25 | CR-001: payroll its own service, in its own office zone, on nodes shared with no rail service? | yes: NFR-019 | assumed: yes |
| 2026-12-25 | CR-001: how does payroll check a named train without making tracking wait? | `tracking.Positions` with a short timeout and rate limit; flag on no answer | assumed: yes |
