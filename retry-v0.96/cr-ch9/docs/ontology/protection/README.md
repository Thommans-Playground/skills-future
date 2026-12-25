---
context: protection
kind: core
status: approved
---

# Protection

Predicts conflicts between trains, warns, stops trains as a last resort and carries dispatchers' orders.

**Not responsible for:** Drawing routes (planning); the onboard protection already fitted.

## Why this boundary

Safety logic changes under its own standard and proof (NFR-009); separating it keeps the safety case small. Train protection is a separate subsystem in ETCS and CBTC (unverified).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [Conflict](conflict.md) | aggregate-root | Warned → Intervened → Cleared |
| [SafeSeparation](safe-separation.md) | value-object |  |
| [MovementOrder](movement-order.md) | aggregate-root | Issued → InForce → Released |
| [ConflictPredicted](conflict-predicted.md) | domain-event |  |
| [StopCommanded](stop-commanded.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `protection.OrderTrain` | call | dispatcher console |
| `ConflictPredicted`, `StopCommanded` | event | display, record |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| tracking | `PositionUpdated`, `TrainWentSilent` events | customer-supplier | positions drive prediction |
| planning | `RouteIssued` event | customer-supplier | routes tell where trains will go |
| network | `network.Control` | conformist | who may give and release orders |
| OnboardComputer | `protection.Onboard` port | anti-corruption layer | warnings and brake commands |

## Model

```mermaid
classDiagram
  direction LR
  class Conflict {
    <<aggregate-root>>
  }
  class SafeSeparation {
    <<value-object>>
  }
  class MovementOrder {
    <<aggregate-root>>
  }
  Conflict "1" --> "1" SafeSeparation : is judged by
  MovementOrder "0..*" --> "0..1" Conflict : may answer
```

## Built as

Its own service, `protection`, an active and standby pair: [hexagon](../../architecture/hexagons.md), [data](../../architecture/data/protection.md), [operations](../../architecture/api/protection.md).

## Rules

- [RULE-006](RULE-006-silent-train-fills-braking-distance.md): A silent train fills its last section and braking distance
- [RULE-007](RULE-007-keep-safe-separation.md): Trains keep safe separation
- [RULE-008](RULE-008-release-by-controller-when-clear.md): Only the controller releases, and only when clear
- [RULE-011](RULE-011-commands-are-authenticated.md): Every command is authenticated
