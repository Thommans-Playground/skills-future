---
context: collision-avoidance
kind: core
status: approved
---

# collision-avoidance

Detecting threatened collisions and alerting, braking and taking dispatchers' stop orders until each is resolved.

**Not responsible for:** positions (train-tracking) and routes (routing), which it reads.

## Why this boundary

The safety function must be small, separate and argued on its own (NFR-003); ERTMS/ETCS keeps supervision and intervention apart from routing in the same way.

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [ThreatenedCollision](threatened-collision.md) | aggregate-root | detected → braking → resolved |
| [SafeSeparation](safe-separation.md) | value-object |  |
| [BrakeCommand](brake-command.md) | value-object |  |
| [StopOrder](stop-order.md) | value-object |  |
| [CollisionDetector](collision-detector.md) | domain-service |  |
| [CollisionThreatened](collision-threatened.md) | domain-event |  |
| [CollisionResolved](collision-resolved.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `collision.threatened` | event | traffic-monitoring |
| `collision.resolved` | event | traffic-monitoring |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| routing | route.issued: the path ahead | customer-supplier | it needs route.issued |
| train-tracking | position.determined, position.lost | customer-supplier | it needs position.determined, position.lost |

## Model

```mermaid
classDiagram
  direction LR
  class ThreatenedCollision {
    <<aggregate-root>>
  }
  class SafeSeparation {
    <<value-object>>
  }
  class BrakeCommand {
    <<value-object>>
  }
  class StopOrder {
    <<value-object>>
  }
  class CollisionDetector {
    <<domain-service>>
  }
  class CollisionThreatened {
    <<domain-event>>
  }
  class CollisionResolved {
    <<domain-event>>
  }
  ThreatenedCollision "1" *-- "0..2" BrakeCommand : issues
  ThreatenedCollision "1" *-- "0..*" StopOrder : receives
  CollisionDetector "1" ..> "0..*" ThreatenedCollision : finds
```

## Built as

Hexagon: [collision-avoidance](../../architecture/hexagons.md#collision-avoidance). Data: [data](../../architecture/data/collision-avoidance.md). Endpoints: [collision-service API](../../architecture/api/collision-service.md).

## Use cases here

UC-005 Avoid collision.
