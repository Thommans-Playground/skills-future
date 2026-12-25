---
uid: 01a2adcd-6825-7c2c-affa-1d44a9fbf025
type: architecture
updated: 2026-12-25
status: draft
---

# Interfaces

Every connection between parts of the system, and to the outside, grouped by zone (see [overview](overview.md)).
Protocols are not chosen; each row says what must be true of it.

## Space to ground and back

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I1 | satellite | users' receivers | navigation signal | interface control document | none: a broadcast (signal authentication later, see REQ-001 examples) | no | the service itself |
| I2 | satellite | monitoring station | navigation signal | interface control document | none: a broadcast | yes: station builds RangingMeasurement and SignalObservation | measurements and checks |
| I3 | uplink station | satellite | space link, not chosen | uploads and telecommands | ground signs each frame; satellite rejects unsigned (NFR-016) | no | uploads and commands |
| I4 | satellite | uplink station | space link, not chosen | Telemetry frames | satellite identity in the frame | yes: telemetry adapter decodes | health and checkout |

## Stations to control centres

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I5 | monitoring station | Navigation, Integrity | own or purchased network, encrypted | measurements and observations | station certificate | yes: station data adapter | `MeasurementFeed`, `ObservationFeed` |
| I6 | Navigation, Constellation | uplink station | own or purchased network, encrypted | uploads and commands | service certificate | yes: uplink adapter | `Uplink`, `SatelliteLink` |
| I7 | site agent | Ground | own or purchased network, encrypted | power, link and equipment state | agent certificate | yes: monitor adapters | `KeepSitePowered`, `KeepLinksUp`, `RepairEquipment` |

## Inside a control centre and between centres

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I8 | operator console | each hexagon's driving ports | not chosen | commands and queries | the signed-in person and role | yes: console adapter | people's actions |
| I9 | Integrity | Navigation `SetHealth` | service call | health request | service credential | no | NFR-001 |
| I10 | Constellation | Navigation `PublishNotice` | service call | notice | service credential | no | planned outages |
| I11 | each hexagon | broker: `integrity.alert_raised`, `constellation.anomaly_detected`, `constellation.satellite_status_changed`, `navigation.message_rejected`, `ground.fault_detected`, all v1 | not chosen | event | broker user per service | no | tell others |
| I12 | each hexagon | Operations `ManageAlerts`, `RecordDecision` | service call | alert, audit record | service credential | no | alerting and audit |
| I13 | prime centre | standby centre | replication, not chosen | store contents | centre certificate | no | NFR-018 |

## Out to providers

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I14 | Constellation launch provider adapter | launch provider | contracted interface | launch reports | contract credential | yes: provider ↔ ours | lift-off, separation |
| I15 | Ground power adapter | purchased power service | standard power interface | supply state | none: physical metering | yes | CTX-013 |
| I16 | Ground link adapter | purchased communications | standard interface | link state | provider credential | yes | CTX-013 |
| I17 | Navigation UTC adapter | time laboratory | bulletin | UTC offsets | laboratory signature | yes | CTX-017 |
| I18 | Operations roster adapter | duty roster | not chosen | shifts and roles | service credential | yes | who is on duty |

## Open questions

- OPEN-011: time to alarm and uplink coverage
