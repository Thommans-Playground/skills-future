---
name: OnboardSystem
context: railway
type: entity
aggregate: Train
status: approved
definition: "A system on board a train whose readings are monitored, such as its brakes or traction (examples, assumed)."
aliases: ["onboard equipment", "equipment item"]
not_to_be_confused_with: []
relations:
  - { verb: "has", to: NormalRange, from_count: "1", to_count: "1" }
attributes:
  - { name: systemId, type: "id", required: true }
  - { name: kind, type: "text", required: true }
sources: [FR-016, FR-018, FR-019, FR-021]
open_questions:
  - "OPEN-011: which onboard systems are monitored and predicted"
---

# OnboardSystem

A system on board a train whose readings are monitored, such as its brakes or traction (examples, assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | entity | Readings, predictions and maintenance all name one system on one train. | value-object: a system has its own history of readings and maintenance | railML 3 rolling stock |
| Aggregate root | Train | It is saved with its Train. | | railML 3 rolling stock |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).

## Built as

Stored in table `rw_onboard_system` of the [railway data](../../architecture/data/railway.md); served by the [railway-service API](../../architecture/api/railway-service.md).
