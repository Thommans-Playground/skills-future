---
context: integrity
kind: core
status: draft
---

# Integrity

Watches every satellite's broadcast signal against what its message predicts, and raises integrity alerts.

**Not responsible for:** Making the messages (navigation); acting on a satellite (constellation).

## Why this boundary

Kept apart from navigation on purpose, so the check is independent of what it checks (FR-004, NFR-008); integrity monitoring is separate in aviation's model (ICAO, unverified).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [IntegrityAlert](integrity-alert.md) | aggregate-root | Raised → Broadcast → AwaitingConfirmation → Cleared |
| [SignalObservation](signal-observation.md) | value-object |  |
| [IntegrityThreshold](integrity-threshold.md) | value-object |  |
| [IntegrityAlertRaised](integrity-alert-raised.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `integrity.alert_raised` | event | Constellation, Navigation, Operations |
| `integrity.ConfirmRestore` | call | supervisors |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| Navigation | the broadcast message, as the interface control document defines it | open host / published language | what the signal should be |
| Ground | `integrity.ObservationFeed` | customer-supplier | observations from monitoring stations |

## Model

```mermaid
classDiagram
  direction LR
  class IntegrityAlert {
    <<aggregate-root>>
  }
  class SignalObservation {
    <<value-object>>
  }
  class IntegrityThreshold {
    <<value-object>>
  }
  IntegrityAlert "1" --> "1..*" SignalObservation : is raised from
  IntegrityAlert "0..*" --> "1" IntegrityThreshold : is judged against
```

## Built as

Data: [integrity data](../../architecture/data/integrity.md). Hexagon: Integrity in [hexagons](../../architecture/hexagons.md). Console operations and errors: [control centre API](../../architecture/api/control-centre.md).

## Rules

| Rule | Statement |
|---|---|
| [RULE-003](RULE-003-mark-unusable-within-the-time-to-alarm.md) | A satellite whose signal error exceeds the integrity threshold is marked unusable in the broadcast within the time to alarm. |
| [RULE-004](RULE-004-return-to-use-only-when-confirmed.md) | A satellite marked unusable after an integrity alert is marked usable only after its signal is back within threshold and a supervisor confirms. |
