---
context: railway
kind: supporting
status: approved
---

# railway

The railway as the other contexts see it: regions and their track sections, and the trains with their onboard systems.

**Not responsible for:** where trains are (train-tracking), what routes they have (routing), and their health (train-health).

## Why this boundary

These are the things every other context names and none changes often; RailTopoModel and railML keep infrastructure and rolling stock as reference data in the same way.

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [Region](region.md) | aggregate-root |  |
| [TrackSection](track-section.md) | entity | available → unavailable |
| [Train](train.md) | aggregate-root |  |
| [OnboardSystem](onboard-system.md) | entity |  |
| [OnboardComputer](onboard-computer.md) | external-system |  |
| [TracksideEquipment](trackside-equipment.md) | external-system |  |
| [TrackSectionClosed](track-section-closed.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `track-section.closed` | event | routing |
| regions, track sections, trains and onboard systems, by ID | query | routing, train-tracking, train-health |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| TracksideEquipment (outside) | an adapter | anti-corruption layer | section failures arrive in the outside system's own format |

## Model

```mermaid
classDiagram
  direction LR
  class Region {
    <<aggregate-root>>
  }
  class TrackSection {
    <<entity>>
  }
  class Train {
    <<aggregate-root>>
  }
  class OnboardSystem {
    <<entity>>
  }
  class OnboardComputer {
    <<external-system>>
  }
  class TracksideEquipment {
    <<external-system>>
  }
  class TrackSectionClosed {
    <<domain-event>>
  }
  Region "1" *-- "1..*" TrackSection : contains
  TrackSection "1" --> "1..*" TrackSection : leads to
  Train "1" *-- "1..*" OnboardSystem : carries
  Train "1" --> "1" OnboardComputer : has
  TracksideEquipment "0..*" --> "1..*" TrackSection : reports on
```

## Built as

Hexagon: [railway](../../architecture/hexagons.md#railway). Data: [data](../../architecture/data/railway.md). Endpoints: [railway-service API](../../architecture/api/railway-service.md).

## Use cases here

None owns its rule here; read by UC-001, UC-002, UC-003, UC-005, UC-006 and UC-008.
