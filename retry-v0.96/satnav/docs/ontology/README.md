# Ontology

One name for each concept, and how they relate. The YAML in each file is the record. Everything here is `draft`: nobody has agreed it yet.

## Context map

Arrows run from upstream (who decides the model) to downstream (who uses it).

```mermaid
flowchart LR
  subgraph Ours["Satellite navigation system"]
    N["Navigation (core)"]
    I["Integrity (core)"]
    K["Constellation (core)"]
    G["Ground (supporting)"]
    O["Operations (supporting)"]
  end
  U["Users' receivers"]:::ext
  LP["Launch provider"]:::ext
  PW["Purchased power"]:::ext
  CP["Purchased communications"]:::ext
  TL["UTC time laboratory"]:::ext
  DR["Duty roster"]:::ext
  N -- "signal · published language" --> U
  N -- "broadcast message · published language" --> I
  I -- "alert raised · customer-supplier" --> K
  I -- "alert raised · customer-supplier" --> N
  K -- "satellite status · customer-supplier" --> N
  K -- "satellite status · customer-supplier" --> I
  G -- "measurements, uplink · customer-supplier" --> N
  G -- "observations · customer-supplier" --> I
  G -- "satellite link · customer-supplier" --> K
  N & I & K & G -- "events · customer-supplier" --> O
  LP -- "lift-off, separation · anti-corruption layer" --> K
  PW -- "power state · anti-corruption layer" --> G
  CP -- "link state · anti-corruption layer" --> G
  TL -- "UTC · anti-corruption layer" --> N
  DR -- "who is on duty · anti-corruption layer" --> O
  classDef ext stroke-dasharray: 4 3
```

| Upstream | Downstream | Kind | What flows | Where it is translated |
|---|---|---|---|---|
| Navigation | users' receivers | open host / published language | the navigation signal | the interface control document (NFR-012) |
| Navigation | Integrity | open host / published language | the broadcast message | the interface control document |
| Integrity | Constellation, Navigation | customer-supplier | `integrity.alert_raised` | none: our own model |
| Constellation | Navigation, Integrity | customer-supplier | `constellation.satellite_status_changed` | none |
| Ground | Navigation, Integrity, Constellation | customer-supplier | measurements, observations, uplink and satellite link | none |
| Navigation, Integrity, Constellation, Ground | Operations | customer-supplier | their events | none |
| Launch provider | Constellation | anti-corruption layer | lift-off and separation reports | the launch service adapter |
| Purchased power | Ground | anti-corruption layer | supply state | the power monitor adapter |
| Purchased communications | Ground | anti-corruption layer | link state | the link monitor adapter |
| UTC time laboratory | Navigation | anti-corruption layer | UTC offsets | the UTC reference adapter |
| Duty roster | Operations | anti-corruption layer | who holds which role on a shift | the roster adapter |

## Concepts

| Concept | Context | DDD type | Meaning |
|---|---|---|---|
| [NavigationMessage](navigation/navigation-message.md) | navigation | aggregate-root | The data one satellite broadcasts for a set period: its orbit and clock, the system time offset, its health, and when the data is valid. |
| [OrbitClockSolution](navigation/orbit-clock-solution.md) | navigation | value-object | The estimate of one satellite's orbit and clock offset at an epoch, with its expected accuracy, from which a navigation message is made. |
| [RangingMeasurement](navigation/ranging-measurement.md) | navigation | value-object | One monitoring station's measurement of its distance to one satellite at one moment, from the satellite's signal. |
| [SystemTime](navigation/system-time.md) | navigation | value-object | The system's own timescale at a moment, with its offset from UTC, as broadcast in every navigation message. |
| [ServiceNotice](navigation/service-notice.md) | navigation | aggregate-root | A notice to users that named satellites will be out of service for a stated period, and why. |
| [IntegrityAlert](integrity/integrity-alert.md) | integrity | aggregate-root | The record that one satellite's broadcast signal went beyond the integrity threshold, from the moment it is seen until a supervisor confirms the satellite can be used again. |
| [SignalObservation](integrity/signal-observation.md) | integrity | value-object | A monitoring station's reading of one satellite's broadcast signal, compared with what the satellite's navigation message predicts. |
| [IntegrityThreshold](integrity/integrity-threshold.md) | integrity | value-object | The largest signal error at which a satellite may still be used, beyond which it must be marked unusable. |
| [Satellite](constellation/satellite.md) | constellation | aggregate-root | One spacecraft of the system, from storage on the ground through launch, service and retirement, with its control mode. |
| [OrbitalSlot](constellation/orbital-slot.md) | constellation | aggregate-root | A position in the constellation's design (an orbital plane and a place in it, with a tolerance box) that one satellite fills. |
| [LaunchCampaign](constellation/launch-campaign.md) | constellation | aggregate-root | The work of getting one satellite from storage into its slot, from the start of launch preparation, with its campaign clock and deadline. |
| [PreparationStep](constellation/preparation-step.md) | constellation | entity | One named step of preparing a satellite for launch (fuelling, final tests, mating to the launcher), with when it was done and by whom. |
| [CheckoutTest](constellation/checkout-test.md) | constellation | entity | One in-orbit test of a satellite's platform, clock or signal, with its result, run before the satellite is declared operational. |
| [Anomaly](constellation/anomaly.md) | constellation | aggregate-root | A satellite's telemetry outside its limits, from detection until the satellite is recovered or declared failed. |
| [Manoeuvre](constellation/manoeuvre.md) | constellation | aggregate-root | A planned firing of a satellite's thrusters to change its orbit: to reach its slot, to stay in it, or to leave for disposal. |
| [ReplacementProposal](constellation/replacement-proposal.md) | constellation | value-object | The system's suggestion, when a satellite fails, of which spare to launch into the vacated slot and by when. |
| [Telemetry](constellation/telemetry.md) | constellation | value-object | A frame of readings a satellite sends about itself (temperatures, power, clock, attitude) at a moment. |
| [Telecommand](constellation/telecommand.md) | constellation | value-object | An authenticated instruction sent to a satellite, with who issued it and why. |
| [GroundSite](ground/ground-site.md) | ground | aggregate-root | A place on the ground that holds system equipment (a control centre, a monitoring station or an uplink station) with its power supply. |
| [GroundEquipment](ground/ground-equipment.md) | ground | aggregate-root | A unit of ground equipment (a receiver, antenna, clock, computer or power unit) that can fail and be repaired, often with a redundant twin. |
| [CommunicationLink](ground/communication-link.md) | ground | aggregate-root | A connection the system needs (ground site to ground site, or uplink to satellite) with a primary and a backup path, own or purchased. |
| [ControlCentre](ground/control-centre.md) | ground | aggregate-root | A ground site from which operators control the satellites and ground sites; one is prime and the other stands by. |
| [WorkOrder](ground/work-order.md) | ground | aggregate-root | The record of one repair job on a unit of ground equipment, from the fault to the unit's return to service. |
| [Alert](operations/alert.md) | operations | aggregate-root | A call for a person's attention about an event the system cannot settle alone, from when it is raised until it is resolved. |
| [SoftwareRelease](operations/software-release.md) | operations | aggregate-root | A version of the software for one ground element or for a satellite's on-board computer, from receipt to installation or rollback. |
| [AuditRecord](operations/audit-record.md) | operations | aggregate-root | The kept record of one command, upload or operator decision: what, who, when and why. |
| [Role](operations/role.md) | operations | value-object | What a person may do in the system: operator, supervisor or maintainer. |
| [Delegation](operations/delegation.md) | operations | value-object | A supervisor's handing of their approvals to one named operator for one shift. |
| [ServiceUser](navigation/service-user.md) | navigation | external-system | Anyone using a receiver to get their position from the broadcast, military or civilian, on land, at sea or in the air. |
| [LaunchProvider](constellation/launch-provider.md) | constellation | external-system | The company whose launch vehicle puts a satellite into orbit, and who reports lift-off and separation. |
| [PowerGrid](ground/power-grid.md) | ground | external-system | The purchased power service that is a ground site's primary supply. |
| [CommsProvider](ground/comms-provider.md) | ground | external-system | A purchased communications service, primary for some links and backup for others. |
| [TimeLaboratory](navigation/time-laboratory.md) | navigation | external-system | The laboratory whose UTC realisation the system time is steered to. |
| [DutyRoster](operations/duty-roster.md) | operations | external-system | The list, kept outside the system, of who holds which role on each shift. |
| [IntegrityAlertRaised](integrity/integrity-alert-raised.md) | integrity | domain-event | A satellite's broadcast signal went beyond the integrity threshold. |
| [AnomalyDetected](constellation/anomaly-detected.md) | constellation | domain-event | A satellite's telemetry went outside its limits. |
| [SatelliteStatusChanged](constellation/satellite-status-changed.md) | constellation | domain-event | A satellite's state or control mode changed. |
| [NavigationMessageRejected](navigation/navigation-message-rejected.md) | navigation | domain-event | A newly computed navigation message failed its independent check. |
| [GroundFaultDetected](ground/ground-fault-detected.md) | ground | domain-event | A ground site lost purchased power, a link failed over, or equipment failed. |

## Events

| Event | Context that publishes | Consumers | What they do with it | Version | Delivery |
|---|---|---|---|---|---|
| `integrity.alert_raised` | Integrity | Constellation, Navigation, Operations | mark the satellite unusable; set its health flag and upload it; alert the operator | 1 | at least once |
| `constellation.anomaly_detected` | Constellation | Navigation, Operations | set the health flag and upload it; alert the operator | 1 | at least once |
| `constellation.satellite_status_changed` | Constellation | Navigation, Integrity | serve or stop serving the satellite; watch it or stop | 1 | at least once |
| `navigation.message_rejected` | Navigation | Operations | alert the operator | 1 | at least once |
| `ground.fault_detected` | Ground | Operations, Navigation | alert the operator; route uploads around a failed link | 1 | at least once |

Each consumer is safe to repeat (at least once delivery).

## Roles and delegation

- One person may hold the operator and maintainer roles; a supervisor is also an operator ([Role](operations/role.md)).
- A supervisor may hand their approvals to one named operator for one shift ([Delegation](operations/delegation.md)); whether every approval may be handed on is OPEN-005.
- An alert is assigned to one person on duty at a time; escalation moves it to the supervisor (RULE-014). A satellite has at most one slot and a slot at most one satellite.

## Rules

| Rule | Context | Statement |
|---|---|---|
| [RULE-001](navigation/RULE-001-upload-only-checked-messages.md) | navigation | A navigation message is uploaded only after it has passed the independent check. |
| [RULE-002](navigation/RULE-002-replace-a-message-before-it-expires.md) | navigation | Each operational satellite broadcasts a navigation message whose validity has not ended. |
| [RULE-003](integrity/RULE-003-mark-unusable-within-the-time-to-alarm.md) | integrity | A satellite whose signal error exceeds the integrity threshold is marked unusable in the broadcast within the time to alarm. |
| [RULE-004](integrity/RULE-004-return-to-use-only-when-confirmed.md) | integrity | A satellite marked unusable after an integrity alert is marked usable only after its signal is back within threshold and a supervisor confirms. |
| [RULE-005](constellation/RULE-005-one-campaign-per-satellite-and-slot.md) | constellation | A launch campaign is opened only for a stored satellite and a vacant slot, and a satellite or slot has at most one open campaign. |
| [RULE-006](constellation/RULE-006-operational-only-after-checkout.md) | constellation | A satellite is declared operational only when every one of its checkout tests has passed. |
| [RULE-007](constellation/RULE-007-replacement-deadline-is-one-week.md) | constellation | A replacement campaign's deadline is 168 hours after its satellite was declared failed. |
| [RULE-008](constellation/RULE-008-unusable-during-a-manoeuvre.md) | constellation | A satellite is marked unusable before any burn is commanded and stays so until a message computed from its new orbit is broadcast. |
| [RULE-009](constellation/RULE-009-no-automatic-commands-in-manual-mode.md) | constellation | No automatic command or upload is sent to a satellite in manual mode. |
| [RULE-010](constellation/RULE-010-commands-are-authenticated-and-recorded.md) | constellation | Every telecommand is authenticated and recorded with who issued it, when and why. |
| [RULE-011](ground/RULE-011-out-of-service-only-behind-a-twin.md) | ground | A unit of ground equipment is taken out of service only after its function has moved to a redundant unit. |
| [RULE-012](operations/RULE-012-another-supervisor-approves-a-release.md) | operations | A software release is approved by a supervisor other than the person who prepared it. |
| [RULE-013](ground/RULE-013-one-centre-in-control.md) | ground | At most one control centre holds control at any time. |
| [RULE-014](operations/RULE-014-escalate-unacknowledged-alerts.md) | operations | An alert not acknowledged within 5 minutes is escalated to the supervisor on duty. |
| [RULE-015](ground/RULE-015-critical-equipment-always-powered.md) | ground | Critical ground equipment is supplied without interruption when purchased power fails. |
| [RULE-016](constellation/RULE-016-release-a-slot-only-when-its-satellite-has-left.md) | constellation | An orbital slot is released only when its satellite is lost, failed or retired. |

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Are these five contexts the right boundaries (navigation, integrity, constellation, ground, operations)? | yes; integrity apart from navigation so the check stays independent | assumed: yes |
| 2026-12-25 | Can one person hold two roles? | operator and maintainer yes; a supervisor is also an operator | assumed: as recommended |
| 2026-12-25 | Can someone act for another? | a supervisor may delegate approvals to one operator for one shift, logged | assumed: as recommended, OPEN-005 for its extent |
| 2026-12-25 | Can a satellite fill more than one slot, or a slot hold more than one satellite? | no: one to one | assumed: one to one |
| 2026-12-25 | Who makes satellites, slots, sites, equipment and links in the records? | outside these use cases (delivery, constellation design, construction) | assumed: out (life_out) |
