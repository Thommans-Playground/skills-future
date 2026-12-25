---
context: planning
kind: core
status: approved
---

# Planning

Plans each region's traffic and draws up, issues and changes each train's route.

**Not responsible for:** Positions (tracking), conflicts (protection) and track state (network).

## Why this boundary

Plans and routes change together and are checked against each other; they are the planners' and dispatchers' words for intent, not for where trains are. Timetabling and path allocation stand apart from train running in railway reference models (TAP TSI, railML: unverified).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [TrafficPlan](traffic-plan.md) | aggregate-root | Draft → Checked → Published → Withdrawn |
| [PlannedService](planned-service.md) | entity |  |
| [TrainRoute](train-route.md) | aggregate-root | Proposed → Issued → Active → Completed → Cancelled → Replaced |
| [RouteSection](route-section.md) | value-object |  |
| [TrafficPlanPublished](traffic-plan-published.md) | domain-event |  |
| [RouteIssued](route-issued.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `planning.PlanTraffic`, `planning.RouteTrain` | call | traffic planner and dispatcher consoles |
| `RouteIssued`, `TrafficPlanPublished` | event | protection, train-health, display |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| network | `network.Sections`, `network.Control` | customer-supplier | routes need section state and who controls the region |
| tracking | `PositionUpdated` event | customer-supplier | a route completes when its train passes the last section |
| Interlocking | `planning.Interlocking` port | anti-corruption layer | existing equipment's protocol kept out of the core |
| OnboardComputer | `planning.Onboard` port | anti-corruption layer | routes shown and acknowledged in the cab |

## Model

```mermaid
classDiagram
  direction LR
  class TrafficPlan {
    <<aggregate-root>>
  }
  class PlannedService {
    <<entity>>
  }
  class TrainRoute {
    <<aggregate-root>>
  }
  class RouteSection {
    <<value-object>>
  }
  TrafficPlan "1" *-- "0..*" PlannedService : contains
  TrainRoute "0..*" --> "0..1" PlannedService : follows
  TrainRoute "1" *-- "1..*" RouteSection : is made of
```

## Built as

Its own service, `planning`, an active and standby pair: [hexagon](../../architecture/hexagons.md), [data](../../architecture/data/planning.md), [operations](../../architecture/api/planning.md).

## Rules

- [RULE-001](RULE-001-plan-services-do-not-overlap.md): Planned services never overlap on a section
- [RULE-002](RULE-002-route-is-feasible.md): A route is feasible before it is issued
- [RULE-003](RULE-003-route-changes-on-acknowledgement.md): A route changes only when the engineer acknowledges
