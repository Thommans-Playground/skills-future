---
name: TrainPosition
context: tracking
type: value-object
status: approved
definition: "Where a train is and how fast it goes at one moment, with its estimated accuracy and whether it is degraded."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: sectionId, type: "TrackSection id", required: true }
  - { name: offset, type: "yards into the section", required: true }
  - { name: speed, type: "mph", required: true }
  - { name: accuracy, type: "yards", required: true }
  - { name: at, type: "date-time", required: true }
  - { name: degraded, type: "yes or no", required: true }
sources: [FR-012, FR-013, FR-014]
open_questions: 
  - "OPEN-010: whether 10 yards is reachable"
---

# TrainPosition

Where a train is and how fast it goes at one moment, with its estimated accuracy and whether it is degraded.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | Each new fix gives a new position; it has no identity of its own. | entity: no one refers to an old position by ID | ETCS position report (unverified) |
