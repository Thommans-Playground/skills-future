---
name: PositionLost
context: train-tracking
type: domain-event
status: approved
definition: "A train's position has not been determined within its reporting interval."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: train, type: "train number", required: true }
  - { name: lastFix, type: "PositionFix", required: true }
sources: [FR-009]
open_questions: []
---

# PositionLost

A train's position has not been determined within its reporting interval.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Monitoring alerts; collision avoidance assumes the worst (RULE-012). | — | VBench only |
