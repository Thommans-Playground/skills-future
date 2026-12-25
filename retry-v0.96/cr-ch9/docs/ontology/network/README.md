---
context: network
kind: supporting
status: approved
---

# Network

Holds the regions and track sections, which sections are in service, and who controls each region.

**Not responsible for:** Where trains are (tracking); the interlocking's own logic.

## Why this boundary

The fixed network and its control change slowly and are read by every other context; topology models (RailTopoModel, railML infrastructure: unverified) keep it apart from operations.

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [Region](region.md) | aggregate-root | Controlled → HandoverOffered |
| [TrackSection](track-section.md) | aggregate-root | InService → OutOfService |
| [Interlocking](interlocking.md) | external-system |  |
| [ControlHandedOver](control-handed-over.md) | domain-event |  |
| [SectionClosed](section-closed.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `network.Sections` | query | planning, tracking |
| `network.Control` | query | planning, protection, interchange |
| `SectionClosed`, `ControlHandedOver` | event | planning, display |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| Interlocking | `network.Occupancy` port | anti-corruption layer | section occupancy reported by existing equipment |

## Model

```mermaid
classDiagram
  direction LR
  class Region {
    <<aggregate-root>>
  }
  class TrackSection {
    <<aggregate-root>>
  }
  Region "1" o-- "1..*" TrackSection : contains
  TrackSection "1" --> "1..*" TrackSection : connects to
  TrackSection "0..*" --> "1" Interlocking : is set by
```

## Built as

Its own service, `network`, an active and standby pair: [hexagon](../../architecture/hexagons.md), [data](../../architecture/data/network.md), [operations](../../architecture/api/network.md).

## Rules

- [RULE-004](RULE-004-one-controller-per-region.md): One controlling dispatcher per region
- [RULE-012](RULE-012-closed-section-blocks-routes.md): A closed section takes no route
