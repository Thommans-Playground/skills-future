---
name: Train
context: railway
type: aggregate-root
status: approved
definition: "A train the operator runs, known by its train number, carrying passengers or freight."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "carries", to: OnboardSystem, from_count: "1", to_count: "1..*", kind: composition }
  - { verb: "has", to: OnboardComputer, from_count: "1", to_count: "1" }
attributes:
  - { name: trainNumber, type: "id", required: true }
  - { name: kind, type: "passenger | freight", required: true }
  - { name: maxSpeed, type: "mph", required: true }
sources: [FR-003, FR-007, FR-016, FR-021]
open_questions: []
life_out: [see, change]
---

# Train

A train the operator runs, known by its train number, carrying passengers or freight.

**Out of its life here:** see, change, because trains are seen in UC-004's region picture and UC-006's onboard state, and their details are kept with the operator's fleet register, which no requirement asks this system to manage (assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Every context holds a train by its number; its onboard systems are kept with it. | separate Train per context: one train number then has no single home | railML 3 rolling stock |
| Aggregate root | Train | It is its own root: what must stay consistent is inside it. | | railML 3 rolling stock |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).

## Built as

Stored in table `rw_train` of the [railway data](../../architecture/data/railway.md); served by the [railway-service API](../../architecture/api/railway-service.md).
