---
context: navigation
kind: core
status: draft
---

# Navigation

Works out where each satellite is and what its clock says, makes the navigation messages, keeps the system time, uploads the messages and tells users of planned outages.

**Not responsible for:** Watching the broadcast for errors (integrity); satellite state (constellation); the uplink stations' hardware (ground).

## Why this boundary

Orbit and clock determination, message generation and upload change together and use the same words; the interface control document is their published language. Comparable systems put them in one control-segment function (general knowledge, unverified).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [NavigationMessage](navigation-message.md) | aggregate-root | Computed → Checked → Rejected → Uploaded → Broadcasting → Superseded → Expired |
| [OrbitClockSolution](orbit-clock-solution.md) | value-object |  |
| [RangingMeasurement](ranging-measurement.md) | value-object |  |
| [SystemTime](system-time.md) | value-object |  |
| [ServiceNotice](service-notice.md) | aggregate-root | Published → Cancelled → Expired |
| [NavigationMessageRejected](navigation-message-rejected.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `navigation.ServeSatellite` | event in | Constellation |
| the navigation signal | published language (interface control document) | users, Integrity |
| `navigation.PublishNotice` | call | Constellation, operators |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| Ground | `navigation.MeasurementFeed`, `navigation.Uplink` | customer-supplier | measurements come from and uploads go through ground stations |
| Constellation | event `constellation.satellite_status_changed` | customer-supplier | which satellites to serve |
| Integrity | event `integrity.alert_raised` | customer-supplier | set the health flag |
| TimeLaboratory | `navigation.UtcReference` | anti-corruption layer | UTC in the laboratory's format |

## Model

```mermaid
classDiagram
  direction LR
  class NavigationMessage {
    <<aggregate-root>>
  }
  class OrbitClockSolution {
    <<value-object>>
  }
  class RangingMeasurement {
    <<value-object>>
  }
  class SystemTime {
    <<value-object>>
  }
  class ServiceNotice {
    <<aggregate-root>>
  }
  NavigationMessage "1" --> "1" OrbitClockSolution : carries
  NavigationMessage "1" --> "1" SystemTime : carries
  NavigationMessage "1" --> "1..*" RangingMeasurement : is computed from
```

## Built as

Data: [navigation data](../../architecture/data/navigation.md). Hexagon: Navigation in [hexagons](../../architecture/hexagons.md). Console operations and errors: [control centre API](../../architecture/api/control-centre.md).

## Rules

| Rule | Statement |
|---|---|
| [RULE-001](RULE-001-upload-only-checked-messages.md) | A navigation message is uploaded only after it has passed the independent check. |
| [RULE-002](RULE-002-replace-a-message-before-it-expires.md) | Each operational satellite broadcasts a navigation message whose validity has not ended. |
