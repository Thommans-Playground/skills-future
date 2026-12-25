---
uid: 01a2adcd-6824-74b6-b07f-0359f8ae3819
type: architecture
updated: 2026-12-25
status: draft
---

# Hexagons: one per bounded context

Each of the five contexts in the [ontology](../ontology/README.md) is a hexagon: a core with its rules, the ports the
core owns, and the adapters at its edge. Each hexagon is built as its own service, because each is a natural
subcontract (CTX-015) and must run at both control centres (NFR-008); the navigation hexagon also has an on-board part
on every satellite. Nothing here is agreed.

```mermaid
flowchart LR
  subgraph G["Ground (supporting)"]
  end
  subgraph N["Navigation (core)"]
  end
  subgraph I["Integrity (core)"]
  end
  subgraph K["Constellation (core)"]
  end
  subgraph O["Operations (supporting)"]
  end
  G -- "MeasurementFeed, Uplink" --> N
  G -- "ObservationFeed" --> I
  G -- "SatelliteLink" --> K
  N -- "broadcast message" --> I
  I -- "SetHealth" --> N
  K -- "SatelliteStatus" --> N
  N & I & K & G -- "AlertSink, AuditTrail" --> O
```

## Context map as ports and adapters

| From | To | Relationship (from the ontology) | Port, owned by | Adapter | Why |
|---|---|---|---|---|---|
| Ground | Navigation | customer-supplier | `MeasurementFeed`, `Uplink`, Navigation | station data adapter; uplink station adapter | Navigation needs measurements in and uploads out; Ground runs the stations |
| Ground | Integrity | customer-supplier | `ObservationFeed`, Integrity | station data adapter | Integrity reads the signal as stations see it |
| Ground | Constellation | customer-supplier | `SatelliteLink`, Constellation | telemetry and command adapter | telemetry and commands pass through ground stations |
| Navigation | Integrity | open host / published language | `BroadcastMessages`, Integrity | reader of the interface control document format | the check must read exactly what users read |
| Integrity | Navigation | customer-supplier | `SetHealth`, Navigation (driving) | in-process call through the service API | an alert must reach the broadcast fast (NFR-001) |
| Integrity | Constellation | customer-supplier | `integrity.alert_raised` event, Constellation (driving) | event consumer | the satellite's state is Constellation's |
| Constellation | Navigation, Integrity | customer-supplier | `SatelliteStatus`, Navigation and Integrity; event `constellation.satellite_status_changed` | status query adapter; event consumer | which satellites to serve and watch |
| Constellation | Navigation | customer-supplier | `NoticePublisher`, Constellation | calls Navigation's `PublishNotice` | manoeuvres and retirement need notices |
| all four | Operations | customer-supplier | `AlertSink`, `AuditTrail`, each hexagon | calls Operations' `ManageAlerts`, `RecordDecision` | alerts and audit decided once |
| Launch provider | Constellation | anti-corruption layer | `LaunchService`, Constellation | launch provider adapter | the provider's terms stay at the edge |
| Purchased power | Ground | anti-corruption layer | `PowerControl`, Ground | power monitor and switchgear adapter | standard power interface (CTX-013) |
| Purchased communications | Ground | anti-corruption layer | `LinkSwitch`, Ground | link monitor adapter | standard communications interface (CTX-013) |
| UTC time laboratory | Navigation | anti-corruption layer | `UtcReference`, Navigation | UTC bulletin adapter | the laboratory's format stays at the edge |
| Duty roster | Operations | anti-corruption layer | `Roster`, Operations | roster adapter | staffing is outside the system |

## Shared mechanisms

| Mechanism | Broad (analysis) | How (design) | Lives in | Hexagons | Use cases |
|---|---|---|---|---|---|
| keeping | an aggregate is kept whole and survives a restart and a control-centre loss | one transaction per aggregate; replicated to the standby centre (NFR-018); store not chosen | one port per aggregate root, such as `Satellites`, `NavigationMessages`; store adapter | all | UC-001, UC-002, UC-003, UC-004, UC-005, UC-006, UC-007, UC-008, UC-009, UC-010, UC-011, UC-012, UC-013, UC-014 |
| time | every decision reads one system clock, steered to UTC | `Clock` port; adapter reads the ground atomic clock ensemble | port `Clock`, clock adapter | all | UC-001, UC-004, UC-007, UC-008, UC-010, UC-011, UC-012, UC-013, UC-014 |
| events | what happened is told to other hexagons at least once; consumers are safe to repeat | `EventPublisher` port; broker not chosen; each consumer keeps the event IDs it has seen | port `EventPublisher`, broker adapter | all | UC-002, UC-003, UC-005, UC-006, UC-008, UC-009, UC-010, UC-012, UC-014 |
| alerting | an event that needs a person becomes an Alert for the person on duty, escalated if not acknowledged (RULE-014) | `AlertSink` port; its adapter calls Operations' `ManageAlerts` | port `AlertSink`; Operations core | all | UC-001, UC-002, UC-003, UC-004, UC-006, UC-007, UC-008, UC-010, UC-011, UC-012, UC-013, UC-014 |
| audit | every command, upload and decision is recorded with who, when and why (RULE-010) | `AuditTrail` port; its adapter calls Operations' `RecordDecision` | port `AuditTrail`; Operations core | all | UC-002, UC-003, UC-004, UC-005, UC-006, UC-007, UC-008, UC-009, UC-012, UC-013, UC-014 |
| who may do what | only a person with the role in [access](../requirements/access.md) may act; a delegation counts for one shift | console adapter passes the signed-in person and role; core policy `Authorisation.allows(person, action)` | core policy in each hexagon; `Roster` port in Operations | all | UC-003, UC-004, UC-005, UC-006, UC-007, UC-008, UC-009, UC-012, UC-013, UC-014 |
| refusals | a refused action changes nothing and says why in operators' words | a `Refused(code, message)` result; the console adapter shows the message | core policy; console adapter | all | UC-002, UC-003, UC-004, UC-005, UC-006, UC-007, UC-008, UC-009, UC-012, UC-013, UC-014 |
| command authentication | every command and upload to a satellite is authenticated (NFR-016) | the `SatelliteLink` and `Uplink` adapters sign each frame; keys held in the ground security module | adapters `SatelliteLink`, `Uplink` | Constellation, Navigation | UC-002, UC-004, UC-005, UC-006, UC-008, UC-009 |
| manual mode guard | no automatic command or upload reaches a satellite in manual mode (RULE-009) | `Satellite.mayCommandAutomatically()`; Navigation asks through `SatelliteStatus` before each upload | core policy, Constellation; port `SatelliteStatus` | Constellation, Navigation | UC-002, UC-006, UC-008 |
| failover | each critical function has a twin that takes over on failure (NFR-008) | hot standby with health checks; the hexagon's core decides the switch, an adapter performs it | core policy; adapters `PowerControl`, `LinkSwitch`, `EquipmentControl` | Ground, Operations | UC-010, UC-011, UC-012, UC-013, UC-014 |

## Time budget

| NFR | Target | Hop | Share |
|---|---|---|---|
| NFR-001 | 10 s | station data adapter in | 0.5 s |
| | | integrity core: compare with the broadcast | 0.5 s |
| | | integrity to navigation, `SetHealth` | 0.5 s |
| | | navigation core: build the health update | 0.5 s |
| | | uplink adapter to the uplink station | 1 s |
| | | uplink to the satellite | 2 s |
| | | satellite puts the flag in its next frame | 3 s |
| NFR-021 | 1 s | telemetry adapter in | 0.2 s |
| | | constellation core: check against limits | 0.3 s |
| NFR-022 | 10 s | on-board fault detection | 1 s |
| | | on-board: flag the signal unusable | 3 s |
| | | telemetry to ground and anomaly recorded | 2 s |
| NFR-023 | 5 s | event in to Operations | 0.5 s |
| | | operations core: assign to the person on duty | 0.5 s |
| | | console adapter: shown on screen | 1 s |
| NFR-024 | 60 s | power monitor detects the loss | 1 s |
| | | uninterruptible supply carries the load meanwhile | 0 s |
| | | backup generator starts | 30 s |
| | | transfer switch moves the load | 5 s |
| NFR-025 | 30 s | link monitor detects the failure | 5 s |
| | | ground core decides the backup path | 1 s |
| | | link switch reconfigures | 10 s |

## Availability

Copies are assumed to fail independently. They do not, fully: the two control centres run the same software, and a
software fault would hit both (OPEN-012).

| NFR | Target | Part | Availability | Copies |
|---|---|---|---|---|
| NFR-009 | 99.9% | control centre | 99.5% | 2 |
| | | uplink station | 98% | 5 |
| | | ground communications path | 99% | 2 |
| | | site power (purchased and backup) | 99% | 2 |
| NFR-007 | 99.5% | control centre | 99.5% | 2 |
| | | uplink station | 98% | 5 |
| | | constellation geometry: 4 usable satellites in view (from simulation, assumed) | 99.6% | 1 |

## Tactics

| NFR | Tactic | Where | Why | Turned down |
|---|---|---|---|---|
| NFR-001 | push an integrity flag at once through any uplink station in view of the satellite, outside the upload cycle | Navigation's `SetHealth` and the `Uplink` adapter | the regular cycle is hours (NFR-002) | wait for the next scheduled upload: far beyond 10 s |
| NFR-022 | on-board fault detection flags the signal before the ground knows | the satellite's on-board part | the ground may not see the satellite when it fails | ground-only detection: misses satellites out of view |
| NFR-003 | partition orbit and clock determination by satellite, run in parallel | Navigation core, a domain service | 30 satellites in 15 minutes | one sequential batch: grows with the constellation |
| NFR-021 | partition telemetry by satellite, one stream each | Constellation's telemetry adapter | 30 frames a second, each checked within 1 s | a shared queue: one slow satellite delays all |

## Navigation

**Kind:** core · **Built as:** its own service at each control centre, plus an on-board part on every satellite

### Why this hexagon

Orbit and clock determination, message generation and upload change together and speak the interface control
document's words ([context](../ontology/navigation/README.md)). A service, because a subcontractor builds it and it
runs at both centres.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| NavigationMessage | its orbit and clock solution and system time | RULE-001, RULE-002 | [NavigationMessage](../ontology/navigation/navigation-message.md#lifecycle) |
| ServiceNotice | nothing else | | [ServiceNotice](../ontology/navigation/service-notice.md#lifecycle) |

Domain services: `OrbitClockDetermination` (solutions from measurements, by satellite), `MessageBuilder` (a message
from a solution and the system time), `MessageChecker` (the independent check). Events it publishes:
`navigation.message_rejected`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `BroadcastSignal` | driving | call | switch a satellite to a new message; transmit its frames | on-board scheduler | on-board and test-bed callers |
| `UpdateNavigationData` | driving | call | run an upload cycle | cycle timer, operator console | timer and console |
| `SetHealth` | driving | call | mark a satellite usable or unusable in its broadcast | Integrity, Constellation | two callers |
| `PublishNotice` | driving | call | publish, change or cancel a service notice | Constellation, operator console | two callers |
| `MeasurementFeed` | driven | call | ranging measurements | core | a fake in tests |
| `IndependentCheck` | driven | call | monitoring data not used to compute the message | core | Integrity's data; a fake in tests |
| `Uplink` | driven | call | send a message to a satellite through an uplink station | core | several stations; a fake |
| `UtcReference` | driven | call | UTC offsets from the time laboratory | core | anti-corruption layer |
| `SatelliteStatus` | driven | call | which satellites are in service, usable, in automatic mode | core | Constellation owns it |
| `SignalTransmitter` | driven | call | the on-board navigation payload | on-board core | payload and simulator |
| `NoticeBoard` | driven | call | where users read notices | core | a website and a broadcast almanac note |
| `NavigationMessages` | driven | call | keep messages | core | mechanism keeping |
| `ServiceNotices` | driven | call | keep notices | core | mechanism keeping |
| `EventPublisher` | driven | event | `navigation.message_rejected` | core | mechanism events |
| `AlertSink` | driven | call | raise an alert | core | mechanism alerting |
| `AuditTrail` | driven | call | record an upload | core | mechanism audit |
| `Clock` | driven | call | the system time | core | mechanism time |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| cycle timer | `UpdateNavigationData` | not chosen | |
| operator console | `UpdateNavigationData`, `PublishNotice` | not chosen | shared console, see Choices still open |
| station data adapter | `MeasurementFeed` | not chosen | |
| uplink station adapter | `Uplink` | not chosen | signs each frame |
| UTC bulletin adapter | `UtcReference` | not chosen | |
| on-board payload driver | `SignalTransmitter`, driven by `BroadcastSignal` | not chosen | on-board software |
| notice website | `NoticeBoard` | not chosen | |

## Integrity

**Kind:** core · **Built as:** its own service at each control centre, with its own monitoring data

### Why this hexagon

Kept apart from Navigation so the check of the broadcast is independent of what made it (FR-004, NFR-008); see the
[context](../ontology/integrity/README.md).

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| IntegrityAlert | its observations | RULE-003, RULE-004 | [IntegrityAlert](../ontology/integrity/integrity-alert.md#lifecycle) |

Domain services: `SignalComparator` (an observation against the broadcast message and the threshold). Events it
publishes: `integrity.alert_raised`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `MonitorSignal` | driving | call | take an observation; confirm a restore | station data adapter, operator console | two callers |
| `ObservationFeed` | driven | call | observations from monitoring stations | core | a fake in tests |
| `BroadcastMessages` | driven | call | the messages satellites are broadcasting | core | published language |
| `HealthFlag` | driven | call | ask Navigation to mark a satellite unusable or usable | core | calls `SetHealth` |
| `IntegrityAlerts` | driven | call | keep alerts | core | mechanism keeping |
| `EventPublisher` | driven | event | `integrity.alert_raised` | core | mechanism events |
| `AlertSink` | driven | call | raise an alert | core | mechanism alerting |
| `AuditTrail` | driven | call | record a confirmation | core | mechanism audit |
| `Clock` | driven | call | the system time | core | mechanism time |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| station data adapter | `ObservationFeed`, drives `MonitorSignal` | not chosen | |
| health flag client | `HealthFlag` | service call | calls Navigation's `SetHealth` |
| operator console | `MonitorSignal` | not chosen | |

## Constellation

**Kind:** core · **Built as:** its own service at each control centre, with on-board fault detection on every satellite

### Why this hexagon

Everything that changes a satellite's state or orbit; spacecraft operations models treat the spacecraft and its
activities together ([context](../ontology/constellation/README.md)).

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| Satellite | its checkout tests | RULE-006, RULE-009, RULE-010 | [Satellite](../ontology/constellation/satellite.md#lifecycle) |
| OrbitalSlot | nothing else | RULE-016 | [OrbitalSlot](../ontology/constellation/orbital-slot.md#lifecycle) |
| LaunchCampaign | its preparation steps | RULE-005, RULE-007 | [LaunchCampaign](../ontology/constellation/launch-campaign.md#lifecycle) |
| Anomaly | nothing else | | [Anomaly](../ontology/constellation/anomaly.md#lifecycle) |
| Manoeuvre | nothing else | RULE-008 | [Manoeuvre](../ontology/constellation/manoeuvre.md#lifecycle) |

Domain services: `FlightDynamics` (orbit prediction, drift, manoeuvre planning), `LimitChecker` (telemetry against
limits), `ReplacementPlanner` (a ReplacementProposal from spares and slots). Events it publishes:
`constellation.anomaly_detected`, `constellation.satellite_status_changed`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `RunLaunchCampaign` | driving | call | open, record, report lift-off and separation, abort | console, launch provider adapter | two callers |
| `CommissionSatellite` | driving | call | run checkout tests; declare operational | console | console and test bed |
| `HandleAnomaly` | driving | call | check telemetry; set control mode; recover; declare failed | telemetry adapter, console | two callers |
| `ReplaceSatellite` | driving | call | propose and order a replacement | console, anomaly handling | two callers |
| `KeepStation` | driving | call | predict drift; plan, change, approve, cancel, run a manoeuvre | timer, console | two callers |
| `RetireSatellite` | driving | call | retire a satellite | console | console and test bed |
| `SatelliteStatus` | driving | call | the state and control mode of each satellite | Navigation, Integrity, console | several callers |
| `SatelliteLink` | driven | call | telemetry in, authenticated commands out, through ground stations | core | stations and simulator |
| `LaunchService` | driven | call | order a launch; hear lift-off and separation | core | anti-corruption layer |
| `NoticePublisher` | driven | call | ask Navigation to publish or cancel a notice | core | calls `PublishNotice` |
| `HealthFlag` | driven | call | ask Navigation to mark a satellite unusable or usable | core | calls `SetHealth` |
| `Satellites`, `OrbitalSlots`, `LaunchCampaigns`, `Anomalies`, `Manoeuvres` | driven | call | keep each aggregate | core | mechanism keeping |
| `EventPublisher` | driven | event | `constellation.anomaly_detected`, `constellation.satellite_status_changed` | core | mechanism events |
| `AlertSink` | driven | call | raise an alert | core | mechanism alerting |
| `AuditTrail` | driven | call | record a command or decision | core | mechanism audit |
| `Clock` | driven | call | the system time | core | mechanism time |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| operator console | the driving ports above | not chosen | |
| telemetry and command adapter | `SatelliteLink`, drives `HandleAnomaly` | not chosen | one stream per satellite; signs commands |
| launch provider adapter | `LaunchService`, drives `RunLaunchCampaign` | not chosen | |
| notice client | `NoticePublisher` | service call | |
| health flag client | `HealthFlag` | service call | |

## Ground

**Kind:** supporting · **Built as:** its own service at each control centre, with an agent at each ground site

### Why this hexagon

Sites, their power, their equipment and its repair, the links, and which centre is in control fail over by the same
patterns and are kept by maintainers ([context](../ontology/ground/README.md)).

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| GroundSite | nothing else | RULE-015 | [GroundSite](../ontology/ground/ground-site.md#lifecycle) |
| GroundEquipment | nothing else | RULE-011 | [GroundEquipment](../ontology/ground/ground-equipment.md#lifecycle) |
| CommunicationLink | nothing else | | [CommunicationLink](../ontology/ground/communication-link.md#lifecycle) |
| ControlCentre | nothing else | RULE-013 | [ControlCentre](../ontology/ground/control-centre.md#lifecycle) |
| WorkOrder | nothing else | | [WorkOrder](../ontology/ground/work-order.md#lifecycle) |

Events it publishes: `ground.fault_detected`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `KeepSitePowered` | driving | call | report power lost, restored, fuel level | power monitor adapter | site agents and test bed |
| `KeepLinksUp` | driving | call | report a link failed or restored | link monitor adapter | site agents and test bed |
| `RepairEquipment` | driving | call | report a fault; take out of service; repair; return; cancel | equipment monitor, maintainer console | two callers |
| `TakeOverControl` | driving | call | report a centre lost; start and confirm a takeover | centre monitor, supervisor console | two callers |
| `PowerControl` | driven | call | switch a site between purchased and backup power | core | switchgear and simulator |
| `LinkSwitch` | driven | call | move a link's traffic to a path | core | own and purchased networks |
| `EquipmentControl` | driven | call | move a function to a unit's twin | core | many equipment kinds |
| `StandbySync` | driven | call | keep the standby centre's data in step; hand control over | core | replication technology not chosen |
| `GroundSites`, `GroundEquipmentRegister`, `CommunicationLinks`, `ControlCentres`, `WorkOrders` | driven | call | keep each aggregate | core | mechanism keeping |
| `EventPublisher` | driven | event | `ground.fault_detected` | core | mechanism events |
| `AlertSink` | driven | call | raise an alert | core | mechanism alerting |
| `AuditTrail` | driven | call | record a takeover or repair | core | mechanism audit |
| `Clock` | driven | call | the system time | core | mechanism time |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| power monitor and switchgear adapter | `PowerControl`, drives `KeepSitePowered` | standard power interface (CTX-013) | |
| link monitor adapter | `LinkSwitch`, drives `KeepLinksUp` | standard communications interfaces (CTX-013) | |
| equipment monitor | `EquipmentControl`, drives `RepairEquipment` | COTS monitoring, not chosen | |
| centre monitor and replication | `StandbySync`, drives `TakeOverControl` | not chosen | |
| maintainer and supervisor console | `RepairEquipment`, `TakeOverControl` | not chosen | |

## Operations

**Kind:** supporting · **Built as:** its own service at each control centre, behind the operator console

### Why this hexagon

What serves people across every other context: alerts, roles, releases and the audit trail
([context](../ontology/operations/README.md)).

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| Alert | nothing else | RULE-014 | [Alert](../ontology/operations/alert.md#lifecycle) |
| SoftwareRelease | nothing else | RULE-012 | [SoftwareRelease](../ontology/operations/software-release.md#lifecycle) |
| AuditRecord | nothing: written once | RULE-010 | none |

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `ManageAlerts` | driving | call | raise, acknowledge, escalate, resolve | every hexagon's `AlertSink`, console, timer | many callers |
| `RecordDecision` | driving | call | record a command or decision | every hexagon's `AuditTrail` | many callers |
| `InstallRelease` | driving | call | receive, approve, install, check, roll back a release | maintainer and supervisor console | console and pipeline |
| `Roster` | driven | call | who is on duty in which role, and delegations | core | anti-corruption layer |
| `ReleaseVerifier` | driven | call | check a release's origin and test report | core | signature tools |
| `SoftwareTarget` | driven | call | install on a ground element or upload to a satellite | core | ground and satellite targets |
| `Alerts`, `SoftwareReleases`, `AuditRecords` | driven | call | keep each aggregate | core | mechanism keeping |
| `ConsoleNotifier` | driven | call | show an alert on the right person's console | core | console and pager |
| `Clock` | driven | call | the system time | core | mechanism time |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| operator console | `ManageAlerts`, `InstallRelease` | not chosen | |
| roster adapter | `Roster` | not chosen | |
| signature verifier | `ReleaseVerifier` | not chosen | |
| ground and satellite installers | `SoftwareTarget` | not chosen | the satellite installer uses Constellation's `SatelliteLink` |
| console and pager notifier | `ConsoleNotifier` | not chosen | |

## Choices still open

| Adapter | Hexagon | What must be chosen | Waits for | Decision |
|---|---|---|---|---|
| store | all | where aggregates are kept, and how they are replicated to the standby centre | NFR-018 numbers | /vbench:adr, not started |
| broker | all | how events are carried between hexagons and centres | nothing | /vbench:adr, not started |
| operator console | all | the console's technology and sign-in | OPEN-005 for roles | /vbench:adr, not started |
| uplink station adapter, telemetry and command adapter | Navigation, Constellation | the space link protocol and its authentication | CTX-010 standards, NFR-016 | /vbench:adr, not started |
| on-board payload driver | Navigation | the on-board computer and its software | satellite design | /vbench:adr, not started |
| UTC bulletin adapter | Navigation | which time laboratory and format | CTX-017 | /vbench:adr, not started |
| launch provider adapter | Constellation | which launch provider and its interface | OPEN-008 | /vbench:adr, not started |
| centre monitor and replication | Ground | how the standby centre is kept in step | NFR-018 | /vbench:adr, not started |
