---
context: interchange
kind: supporting
status: approved
---

# Interchange

Offers, accepts and completes trains crossing the boundary with neighbouring operators.

**Not responsible for:** Routing inside the network (planning).

## Why this boundary

The neighbours' models differ and change on their own; an anti-corruption layer here keeps them out of the core (TAF/TAP TSI: unverified).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [TrainHandover](train-handover.md) | aggregate-root | Offered → Accepted → Refused → Completed |
| [NeighbourTrafficSystem](neighbour-traffic-system.md) | external-system |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `interchange.Handover` | call | dispatcher console |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| NeighbourTrafficSystem | `interchange.Neighbour` port | anti-corruption layer | neighbours' formats kept out of the core |
| planning | `planning.Routes` query | customer-supplier | which trains are due at the boundary |
| tracking | `PositionUpdated` event | customer-supplier | when the train passes the boundary point |

## Model

```mermaid
classDiagram
  direction LR
  class TrainHandover {
    <<aggregate-root>>
  }
  TrainHandover "0..*" --> "1" NeighbourTrafficSystem : is agreed with
```

## Built as

Its own service, `interchange`, an active and standby pair: [hexagon](../../architecture/hexagons.md), [data](../../architecture/data/interchange.md), [operations](../../architecture/api/interchange.md).

## Rules

- [RULE-013](RULE-013-responsibility-moves-at-boundary.md): Responsibility moves at the boundary point
