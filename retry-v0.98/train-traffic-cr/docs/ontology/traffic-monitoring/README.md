---
context: traffic-monitoring
kind: supporting
status: approved
---

# traffic-monitoring

Showing dispatchers every train in their region and raising and clearing the alerts they must act on.

**Not responsible for:** detecting the conditions themselves: each context reports its own.

## Why this boundary

One place for what a dispatcher sees; VBench only, since the reference models describe exchange formats rather than control-room views.

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [Alert](alert.md) | aggregate-root | raised → cleared |
| [DeviationTolerance](deviation-tolerance.md) | value-object |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| routing | route.issued: planned positions | customer-supplier | it needs route.issued |
| train-tracking | position.determined, position.lost | customer-supplier | it needs position.determined, position.lost |
| collision-avoidance | collision.threatened, collision.resolved | customer-supplier | it needs collision.threatened, collision.resolved |
| train-health | reading.out-of-range, failure.likely | customer-supplier | it needs reading.out-of-range, failure.likely |

## Model

```mermaid
classDiagram
  direction LR
  class Alert {
    <<aggregate-root>>
  }
  class DeviationTolerance {
    <<value-object>>
  }
```

## Built as

Hexagon: [traffic-monitoring](../../architecture/hexagons.md#traffic-monitoring). Data: [data](../../architecture/data/traffic-monitoring.md). Endpoints: [monitoring-service API](../../architecture/api/monitoring-service.md).

## Use cases here

UC-004 Monitor traffic; it also raises the alerts of UC-001, UC-005, UC-006 and UC-007.
