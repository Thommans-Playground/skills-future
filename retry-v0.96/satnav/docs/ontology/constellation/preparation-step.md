---
name: PreparationStep
context: constellation
type: entity
aggregate: LaunchCampaign
status: draft
definition: "One named step of preparing a satellite for launch (fuelling, final tests, mating to the launcher), with when it was done and by whom."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: name, type: "text", required: true }
  - { name: completedAt, type: "time", required: false }
  - { name: recordedBy, type: "person", required: false }
sources: [FR-012]
open_questions: []
---

# PreparationStep

One named step of preparing a satellite for launch (fuelling, final tests, mating to the launcher), with when it was done and by whom.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | entity | Each step is recorded and corrected on its own within its campaign. | value-object: a step is updated when done | general knowledge |
| Aggregate root | LaunchCampaign | Steps only matter inside their campaign's clock. |  |  |

## Built as

Stored in table `con_preparation_step` of the [constellation data](../../architecture/data/constellation.md); its hexagon is Constellation in [hexagons](../../architecture/hexagons.md).
