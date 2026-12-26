---
context: routing
kind: core
status: approved
---

# routing

Planning a region's traffic and drawing up, approving and replacing each train's route, without ever giving one section to two trains.

**Not responsible for:** where a train really is (train-tracking) and stopping trains in danger (collision-avoidance).

## Why this boundary

Plans, routes and reservations must stay consistent with each other; ERTMS/ETCS and railML timetables keep route setting apart from train detection in the same way.

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [TrafficPlan](traffic-plan.md) | aggregate-root | draft → active → ended |
| [PlannedPath](planned-path.md) | entity |  |
| [Route](route.md) | aggregate-root | proposed → issued → completed → rejected → superseded |
| [RouteStep](route-step.md) | value-object |  |
| [SectionReservation](section-reservation.md) | aggregate-root |  |
| [Router](router.md) | domain-service |  |
| [RouteIssued](route-issued.md) | domain-event |  |
| [NeighbouringOperatorSystem](neighbouring-operator-system.md) | external-system |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `route.issued` | event | train-tracking, collision-avoidance, traffic-monitoring, train-health |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| railway | regions, sections, trains; track-section.closed | open host / published language | it needs regions, sections, trains; track-section.closed |
| train-tracking | position.determined: a train has reached its destination | customer-supplier | it needs position.determined |
| NeighbouringOperatorSystem (outside) | an adapter | anti-corruption layer | trains handed over at the boundary arrive in the outside system's own format |

## Model

```mermaid
classDiagram
  direction LR
  class TrafficPlan {
    <<aggregate-root>>
  }
  class PlannedPath {
    <<entity>>
  }
  class Route {
    <<aggregate-root>>
  }
  class RouteStep {
    <<value-object>>
  }
  class SectionReservation {
    <<aggregate-root>>
  }
  class Router {
    <<domain-service>>
  }
  class RouteIssued {
    <<domain-event>>
  }
  class NeighbouringOperatorSystem {
    <<external-system>>
  }
  TrafficPlan "1" *-- "0..*" PlannedPath : contains
  Route "1" *-- "1..*" RouteStep : is made of
  Route "0..*" --> "0..1" PlannedPath : follows
  SectionReservation "0..*" --> "0..*" Route : holds time for
  Router "1" ..> "0..*" Route : draws up
```

## Built as

Hexagon: [routing](../../architecture/hexagons.md#routing). Data: [data](../../architecture/data/routing.md). Endpoints: [routing-service API](../../architecture/api/routing-service.md).

## Use cases here

UC-002 Plan traffic; UC-003 Route train.
