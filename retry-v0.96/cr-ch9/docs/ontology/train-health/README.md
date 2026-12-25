---
context: train-health
kind: supporting
status: approved
---

# Train health

Watches onboard units, predicts their failure against the journey, and keeps maintenance records.

**Not responsible for:** Where the train is (tracking); repairing it.

## Why this boundary

Condition monitoring and maintenance share the unit's history; ISO 13374 draws the same line (unverified).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [MonitoredUnit](monitored-unit.md) | aggregate-root | Normal → AtRisk → Alarm |
| [SensorReading](sensor-reading.md) | value-object |  |
| [FailurePrediction](failure-prediction.md) | value-object |  |
| [MaintenanceRecord](maintenance-record.md) | aggregate-root | Recorded → Corrected |
| [UnitAlarmRaised](unit-alarm-raised.md) | domain-event |  |
| [FailureRiskRaised](failure-risk-raised.md) | domain-event |  |
| [MaintenanceRecorded](maintenance-recorded.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `health.RecordMaintenance` | call | maintenance console |
| `UnitAlarmRaised`, `FailureRiskRaised` | event | display, cab |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| OnboardComputer | `health.Sensors` port | anti-corruption layer | sensor readings |
| planning | `planning.Routes` query | customer-supplier | the route ahead for prediction |
| tracking | `PositionUpdated` event | customer-supplier | where the train is on its route |

## Model

```mermaid
classDiagram
  direction LR
  class MonitoredUnit {
    <<aggregate-root>>
  }
  class SensorReading {
    <<value-object>>
  }
  class FailurePrediction {
    <<value-object>>
  }
  class MaintenanceRecord {
    <<aggregate-root>>
  }
  MonitoredUnit "1" *-- "0..*" SensorReading : has
  MonitoredUnit "1" *-- "0..1" FailurePrediction : has
  MonitoredUnit "1" --> "0..*" MaintenanceRecord : is serviced by
  MaintenanceRecord "0..1" --> "0..1" MaintenanceRecord : corrects
```

## Built as

Its own service, `train-health`, an active and standby pair: [hexagon](../../architecture/hexagons.md), [data](../../architecture/data/train-health.md), [operations](../../architecture/api/train-health.md).

## Rules

- [RULE-009](RULE-009-maintenance-records-append-only.md): Maintenance records are never changed
- [RULE-010](RULE-010-predict-from-last-maintenance.md): Predictions start from the last maintenance
