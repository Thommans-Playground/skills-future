---
name: Satellite
context: constellation
type: aggregate-root
status: draft
definition: "One spacecraft of the system, from storage on the ground through launch, service and retirement, with its control mode."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "occupies", to: OrbitalSlot, from_count: "0..1", to_count: "0..1" }
  - { verb: "has", to: CheckoutTest, from_count: "1", to_count: "0..*", kind: composition }
  - { verb: "reports", to: Telemetry, from_count: "1", to_count: "0..*" }
  - { verb: "receives", to: Telecommand, from_count: "1", to_count: "0..*" }
attributes:
  - { name: id, type: "satellite number", required: true }
  - { name: slot, type: "OrbitalSlot id", required: false }
  - { name: controlMode, type: "automatic | manual", required: true }
  - { name: launchedAt, type: "time", required: false }
  - { name: designLifeEnds, type: "date", required: false }
sources: [FR-001, FR-011, FR-013, FR-016, FR-018, FR-019, FR-020, FR-024, FR-025, FR-027, FR-031]
life_out: [make]
open_questions:
  - "OPEN-010: what ends a satellite's service"
---

# Satellite

One spacecraft of the system, from storage on the ground through launch, service and retirement, with its control mode.

A satellite enters the records when the manufacturer delivers it as a spare (Stored); that delivery is outside these use cases (life_out: make, assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Each satellite has an identity and a long life whose state everything else reads. |  | CCSDS and ECSS space operations models (spacecraft as the managed item), unverified |
| Aggregate root | Satellite | Its state, control mode and checkout results must change together; slots and campaigns are held by id. |  |  |

## Built as

Stored in table `con_satellite` of the [constellation data](../../architecture/data/constellation.md); its hexagon is Constellation in [hexagons](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/satellite-states.puml) and each use case's own state diagram draw from it, and name the same states. Each move cites the use case step that makes it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Stored` | built and kept on the ground as a spare | no |
| `InPreparation` | being prepared for launch under a campaign | no |
| `Launched` | launched; not yet in contact or not yet placed | no |
| `Lost` | the launch failed or contact was never made | yes |
| `Placing` | in contact, being manoeuvred into its slot | no |
| `InCheckout` | in its slot, its checkout tests running | no |
| `Operational` | in service and usable by users | no |
| `Unusable` | in service but marked unusable in the broadcast | no |
| `Failed` | declared failed; awaiting retirement | no |
| `Retired` | moved to its disposal orbit and passivated | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| `Stored` | campaign opened | supervisor | RULE-005 | `InPreparation` | slot Reserved | UC-004 step 2 |
| `InPreparation` | lift-off | launch provider |  | `Launched` |  | UC-004 step 4 |
| `Launched` | telemetry acquired | system |  | `Placing` |  | UC-004 step 6 |
| `Launched` | launch failed or no contact | launch provider or system |  | `Lost` | slot released | UC-004 5a |
| `Placing` | slot reached | system |  | `InCheckout` |  | UC-004 step 8 |
| `InCheckout` | declare operational | supervisor | RULE-006 | `Operational` | broadcast starts; slot Occupied | UC-005 step 5 |
| `InCheckout` | declare failed | supervisor |  | `Failed` |  | UC-005 2a |
| `Operational` | integrity alert, anomaly, manoeuvre or retirement | system |  | `Unusable` | health flag broadcast | UC-006 step 2 |
| `Unusable` | recovered, confirmed or manoeuvre done | operator or supervisor | RULE-004, RULE-008 | `Operational` |  | UC-006 step 8 |
| `Unusable` | declare failed | supervisor |  | `Failed` | replacement proposed | UC-006 6a |
| `Failed` | retire | supervisor |  | `Retired` | slot released | UC-009 step 6 |
| `Unusable` | retire | supervisor |  | `Retired` | slot released | UC-009 step 6 |
| `InPreparation` | campaign aborted | supervisor | before lift-off | `Stored` | slot Vacant | UC-004 3a |

### Refused moves

Every move not listed above is refused.

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Operational` | campaign opened | refuses: "Satellite is not in storage" | AC-004-08 |
| `InCheckout` | declare operational with a test not passed | refuses: "Checkout test <name> has not passed" | AC-005-04 |
