---
context: ground
kind: supporting
status: draft
---

# Ground

The ground sites, their power, their equipment and its repair, the communication links and which control centre is in control.

**Not responsible for:** Alerts to people (operations); software releases (operations).

## Why this boundary

Ground infrastructure is kept in service by maintainers and fails over by the same patterns; asset-management models group sites, equipment and work orders (ISO 55000, unverified).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [GroundSite](ground-site.md) | aggregate-root | OnPurchasedPower → OnBackupPower → Unpowered |
| [GroundEquipment](ground-equipment.md) | aggregate-root | InService → Standby → OutOfService → UnderRepair |
| [CommunicationLink](communication-link.md) | aggregate-root | OnPrimary → OnBackup → Down |
| [ControlCentre](control-centre.md) | aggregate-root | Prime → Standby → TakingOver → Lost |
| [WorkOrder](work-order.md) | aggregate-root | Open → InProgress → Closed → Cancelled |
| [GroundFaultDetected](ground-fault-detected.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `ground.fault_detected` | event | Operations, Navigation |
| `ground.Uplink`, `ground.StationData` | call | Navigation, Integrity, Constellation |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| PowerGrid | `ground.PowerMonitor` | anti-corruption layer | the supply's standard interface (CTX-013) |
| CommsProvider | `ground.LinkMonitor` | anti-corruption layer | the provider's standard interface (CTX-013) |

## Model

```mermaid
classDiagram
  direction LR
  class GroundSite {
    <<aggregate-root>>
  }
  class GroundEquipment {
    <<aggregate-root>>
  }
  class CommunicationLink {
    <<aggregate-root>>
  }
  class ControlCentre {
    <<aggregate-root>>
  }
  class WorkOrder {
    <<aggregate-root>>
  }
  GroundSite "1" --> "1..*" GroundEquipment : houses
  GroundEquipment "0..1" --> "0..1" GroundEquipment : is backed up by
  ControlCentre "0..1" --> "1" GroundSite : is located at
  WorkOrder "0..*" --> "1" GroundEquipment : repairs
```

## Built as

Data: [ground data](../../architecture/data/ground.md). Hexagon: Ground in [hexagons](../../architecture/hexagons.md). Console operations and errors: [control centre API](../../architecture/api/control-centre.md).

## Rules

| Rule | Statement |
|---|---|
| [RULE-011](RULE-011-out-of-service-only-behind-a-twin.md) | A unit of ground equipment is taken out of service only after its function has moved to a redundant unit. |
| [RULE-013](RULE-013-one-centre-in-control.md) | At most one control centre holds control at any time. |
| [RULE-015](RULE-015-critical-equipment-always-powered.md) | Critical ground equipment is supplied without interruption when purchased power fails. |
