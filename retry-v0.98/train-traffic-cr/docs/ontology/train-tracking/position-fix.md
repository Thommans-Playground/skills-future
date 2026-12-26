---
name: PositionFix
context: train-tracking
type: value-object
status: approved
definition: "A train's position along the track and its speed at one moment, with the error estimated for each and the sources used."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: section, type: "section id", required: true }
  - { name: offset, type: "yards", required: true }
  - { name: speed, type: "mph", required: true }
  - { name: at, type: "time", required: true }
  - { name: positionError, type: "yards", required: true }
  - { name: speedError, type: "mph", required: true }
  - { name: usedGps, type: "yes | no", required: true }
sources: [FR-007, FR-008]
open_questions: []
---

# PositionFix

A train's position along the track and its speed at one moment, with the error estimated for each and the sources used.

Rules: RULE-005, RULE-007.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Defined wholly by its values; a new fix replaces the old. | entity: no one refers to a past fix by identity | TAF/TAP TSI train running information |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).

## Built as

Stored in table `tt_position_fix` of the [train-tracking data](../../architecture/data/train-tracking.md); served by the [tracking-service API](../../architecture/api/tracking-service.md).
