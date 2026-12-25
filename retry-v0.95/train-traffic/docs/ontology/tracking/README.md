---
context: tracking
kind: core
status: approved
---

# Tracking

Knows each train and where it is, fusing GPS with the railway's own sources.

**Not responsible for:** What the train is planned to do (planning); its equipment health (train-health).

## Why this boundary

Positions change many times a second and are read by everyone; keeping them apart lets the fusion change with new sensors (NFR-016). ETCS keeps position reporting separate from movement authority (unverified).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [Train](train.md) | aggregate-root | Reporting → Degraded → Silent → Gone |
| [TrainPosition](train-position.md) | value-object |  |
| [PositionFix](position-fix.md) | value-object |  |
| [NavstarGps](navstar-gps.md) | external-system |  |
| [WaysideDetector](wayside-detector.md) | external-system |  |
| [OnboardComputer](onboard-computer.md) | external-system |  |
| [PositionUpdated](position-updated.md) | domain-event |  |
| [TrainWentSilent](train-went-silent.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `tracking.Positions` | query | display, interchange |
| `PositionUpdated`, `TrainWentSilent` | event | protection, train-health, interchange, planning |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| NavstarGps | `tracking.GpsFeed` port | anti-corruption layer | GPS fixes |
| WaysideDetector | `tracking.Detections` port | anti-corruption layer | existing detectors |
| OnboardComputer | `tracking.Odometry` port | anti-corruption layer | odometry from existing onboard computers |
| network | `network.Sections` | conformist | positions are placed on sections |

## Model

```mermaid
classDiagram
  direction LR
  class Train {
    <<aggregate-root>>
  }
  class TrainPosition {
    <<value-object>>
  }
  class PositionFix {
    <<value-object>>
  }
  Train "1" *-- "0..1" TrainPosition : has
  Train "1" --> "1" OnboardComputer : is fitted with
  NavstarGps "1" --> "0..*" PositionFix : provides
  WaysideDetector "1" --> "0..*" PositionFix : provides
```

## Built as

Its own service, `tracking`, an active and standby pair: [hexagon](../../architecture/hexagons.md), [data](../../architecture/data/tracking.md), [operations](../../architecture/api/tracking.md).

## Rules

- [RULE-005](RULE-005-position-degraded-beyond-accuracy.md): A position worse than 10 yards is degraded
