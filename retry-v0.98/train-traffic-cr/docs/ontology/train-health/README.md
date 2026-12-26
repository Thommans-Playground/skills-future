---
context: train-health
kind: supporting
status: approved
---

# train-health

Watching onboard readings, predicting failures against the route ahead, and keeping maintenance records.

**Not responsible for:** the trains and their onboard systems themselves (railway) and alerting (traffic-monitoring).

## Why this boundary

Readings, predictions and maintenance history are read together to judge a train's health; VBench only, as no rail reference model was opened.

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [OnboardReading](onboard-reading.md) | value-object |  |
| [NormalRange](normal-range.md) | value-object |  |
| [FailurePrediction](failure-prediction.md) | aggregate-root |  |
| [FailureThreshold](failure-threshold.md) | value-object |  |
| [MaintenanceRecord](maintenance-record.md) | aggregate-root |  |
| [FailurePredictor](failure-predictor.md) | domain-service |  |
| [ReadingOutOfRange](reading-out-of-range.md) | domain-event |  |
| [FailureLikely](failure-likely.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `reading.out-of-range` | event | traffic-monitoring |
| `failure.likely` | event | traffic-monitoring |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| railway | trains and onboard systems | conformist | it needs trains and onboard systems |
| routing | route.issued: where the route ends | customer-supplier | it needs route.issued |
| OnboardComputer (outside) | an adapter | anti-corruption layer | onboard readings arrive in the outside system's own format |

## Model

```mermaid
classDiagram
  direction LR
  class OnboardReading {
    <<value-object>>
  }
  class NormalRange {
    <<value-object>>
  }
  class FailurePrediction {
    <<aggregate-root>>
  }
  class FailureThreshold {
    <<value-object>>
  }
  class MaintenanceRecord {
    <<aggregate-root>>
  }
  class FailurePredictor {
    <<domain-service>>
  }
  class ReadingOutOfRange {
    <<domain-event>>
  }
  class FailureLikely {
    <<domain-event>>
  }
  FailurePredictor "1" ..> "0..*" FailurePrediction : produces
```

## Built as

Hexagon: [train-health](../../architecture/hexagons.md#train-health). Data: [data](../../architecture/data/train-health.md). Endpoints: [health-service API](../../architecture/api/health-service.md).

## Use cases here

UC-006 Monitor train systems; UC-007 Predict failure; UC-008 Log maintenance.
