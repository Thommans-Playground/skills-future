---
context: constellation
kind: core
status: draft
---

# Constellation

Each satellite's life from storage to retirement: launch campaigns, placement, checkout, anomalies, manoeuvres, replacement and the orbital slots.

**Not responsible for:** The navigation data the satellites broadcast (navigation); ground equipment (ground).

## Why this boundary

Everything that changes a satellite's state or orbit; spacecraft operations models (CCSDS, ECSS) treat the spacecraft and its activities together (unverified).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [Satellite](satellite.md) | aggregate-root | Stored → InPreparation → Launched → Lost → Placing → InCheckout → Operational → Unusable → Failed → Retired |
| [OrbitalSlot](orbital-slot.md) | aggregate-root | Vacant → Reserved → Occupied |
| [LaunchCampaign](launch-campaign.md) | aggregate-root | Preparing → Launched → Completed → Failed → Aborted |
| [PreparationStep](preparation-step.md) | entity |  |
| [CheckoutTest](checkout-test.md) | entity |  |
| [Anomaly](anomaly.md) | aggregate-root | Detected → Recovering → Resolved → Unrecoverable |
| [Manoeuvre](manoeuvre.md) | aggregate-root | Planned → Approved → Executing → Completed → Cancelled → Failed |
| [ReplacementProposal](replacement-proposal.md) | value-object |  |
| [Telemetry](telemetry.md) | value-object |  |
| [Telecommand](telecommand.md) | value-object |  |
| [AnomalyDetected](anomaly-detected.md) | domain-event |  |
| [SatelliteStatusChanged](satellite-status-changed.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `constellation.satellite_status_changed` | event | Navigation, Integrity |
| `constellation.anomaly_detected` | event | Navigation, Operations |
| `constellation.SatelliteStatus` | query | operators |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| LaunchProvider | `constellation.LaunchService` | anti-corruption layer | the provider reports lift-off and separation in its own terms |
| Integrity | event `integrity.alert_raised` | customer-supplier | mark the satellite unusable |
| Ground | `constellation.SatelliteLink` | customer-supplier | telemetry and commands pass through ground stations |

## Model

```mermaid
classDiagram
  direction LR
  class Satellite {
    <<aggregate-root>>
  }
  class OrbitalSlot {
    <<aggregate-root>>
  }
  class LaunchCampaign {
    <<aggregate-root>>
  }
  class PreparationStep {
    <<entity>>
  }
  class CheckoutTest {
    <<entity>>
  }
  class Anomaly {
    <<aggregate-root>>
  }
  class Manoeuvre {
    <<aggregate-root>>
  }
  class ReplacementProposal {
    <<value-object>>
  }
  class Telemetry {
    <<value-object>>
  }
  class Telecommand {
    <<value-object>>
  }
  Satellite "0..1" --> "0..1" OrbitalSlot : occupies
  Satellite "1" --> "0..*" CheckoutTest : has
  Satellite "1" --> "0..*" Telemetry : reports
  Satellite "1" --> "0..*" Telecommand : receives
  LaunchCampaign "0..*" --> "1" Satellite : puts
  LaunchCampaign "0..*" --> "1" OrbitalSlot : fills
  LaunchCampaign "1" --> "1..*" PreparationStep : has
  Anomaly "0..*" --> "1" Satellite : concerns
  Anomaly "1" --> "1..*" Telemetry : is seen in
  Manoeuvre "0..*" --> "1" Satellite : moves
```

## Built as

Data: [constellation data](../../architecture/data/constellation.md). Hexagon: Constellation in [hexagons](../../architecture/hexagons.md). Console operations and errors: [control centre API](../../architecture/api/control-centre.md).

## Rules

| Rule | Statement |
|---|---|
| [RULE-005](RULE-005-one-campaign-per-satellite-and-slot.md) | A launch campaign is opened only for a stored satellite and a vacant slot, and a satellite or slot has at most one open campaign. |
| [RULE-006](RULE-006-operational-only-after-checkout.md) | A satellite is declared operational only when every one of its checkout tests has passed. |
| [RULE-007](RULE-007-replacement-deadline-is-one-week.md) | A replacement campaign's deadline is 168 hours after its satellite was declared failed. |
| [RULE-008](RULE-008-unusable-during-a-manoeuvre.md) | A satellite is marked unusable before any burn is commanded and stays so until a message computed from its new orbit is broadcast. |
| [RULE-009](RULE-009-no-automatic-commands-in-manual-mode.md) | No automatic command or upload is sent to a satellite in manual mode. |
| [RULE-010](RULE-010-commands-are-authenticated-and-recorded.md) | Every telecommand is authenticated and recorded with who issued it, when and why. |
| [RULE-016](RULE-016-release-a-slot-only-when-its-satellite-has-left.md) | An orbital slot is released only when its satellite is lost, failed or retired. |
