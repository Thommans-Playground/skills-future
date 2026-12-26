---
name: FailureLikely
context: train-health
type: domain-event
status: approved
definition: "A failure prediction has risen above its threshold."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: prediction, type: "FailurePrediction", required: true }
sources: [FR-020]
open_questions: []
---

# FailureLikely

A failure prediction has risen above its threshold.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | Monitoring alerts the dispatcher. | — | VBench only |
