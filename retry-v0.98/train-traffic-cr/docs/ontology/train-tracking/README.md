---
context: train-tracking
kind: core
status: approved
---

# train-tracking

Knowing where every train is and how fast it goes, from GPS and the system's own location sensors.

**Not responsible for:** what a train should do next (routing) or whether two trains are too close (collision-avoidance).

## Why this boundary

Fusing sensor readings changes for its own reasons (new sensors, new hardware: CTX-008); TAF/TAP train running information keeps position reporting apart from planning.

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [TrackedTrain](tracked-train.md) | aggregate-root | tracked → degraded → lost |
| [PositionFix](position-fix.md) | value-object |  |
| [SensorReading](sensor-reading.md) | value-object |  |
| [PositionEstimator](position-estimator.md) | domain-service |  |
| [NavstarGps](navstar-gps.md) | external-system |  |
| [LocationSensor](location-sensor.md) | external-system |  |
| [PositionDetermined](position-determined.md) | domain-event |  |
| [PositionLost](position-lost.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `position.determined` | event | collision-avoidance, traffic-monitoring, routing |
| `position.lost` | event | collision-avoidance, traffic-monitoring |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| railway | sections and trains | conformist | it needs sections and trains |
| routing | route.issued: the expected path | customer-supplier | it needs route.issued |
| NavstarGps (outside) | an adapter | anti-corruption layer | satellite readings arrive in the outside system's own format |
| LocationSensor (outside) | an adapter | anti-corruption layer | location readings arrive in the outside system's own format |

## Model

```mermaid
classDiagram
  direction LR
  class TrackedTrain {
    <<aggregate-root>>
  }
  class PositionFix {
    <<value-object>>
  }
  class SensorReading {
    <<value-object>>
  }
  class PositionEstimator {
    <<domain-service>>
  }
  class NavstarGps {
    <<external-system>>
  }
  class LocationSensor {
    <<external-system>>
  }
  class PositionDetermined {
    <<domain-event>>
  }
  class PositionLost {
    <<domain-event>>
  }
  TrackedTrain "1" --> "0..1" PositionFix : has latest
  SensorReading "0..*" --> "1" LocationSensor : comes from
  PositionEstimator "1" ..> "0..*" PositionFix : produces
  NavstarGps "1" --> "0..*" SensorReading : provides
```

## Built as

Hexagon: [train-tracking](../../architecture/hexagons.md#train-tracking). Data: [data](../../architecture/data/train-tracking.md). Endpoints: [tracking-service API](../../architecture/api/tracking-service.md).

## Use cases here

UC-001 Track train location.
