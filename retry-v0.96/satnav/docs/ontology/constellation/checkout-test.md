---
name: CheckoutTest
context: constellation
type: entity
aggregate: Satellite
status: draft
definition: "One in-orbit test of a satellite's platform, clock or signal, with its result, run before the satellite is declared operational."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: name, type: "text", required: true }
  - { name: result, type: "not run | passed | failed", required: true }
  - { name: runAt, type: "time", required: false }
sources: [FR-015, FR-016]
open_questions: []
---

# CheckoutTest

One in-orbit test of a satellite's platform, clock or signal, with its result, run before the satellite is declared operational.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | entity | A test is run, failed and re-run; its result changes. |  | in-orbit test practice, general knowledge |
| Aggregate root | Satellite | Declaring operational reads all results in one save (RULE-006). |  |  |

## Built as

Stored in table `con_checkout_test` of the [constellation data](../../architecture/data/constellation.md); its hexagon is Constellation in [hexagons](../../architecture/hexagons.md).
