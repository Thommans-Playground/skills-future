---
name: UnitAlarmRaised
context: train-health
type: domain-event
status: approved
definition: "A monitored unit's reading left its safe range."
aliases: []
not_to_be_confused_with: []
relations: []
attributes: 
  - { name: unitId, type: "id", required: true }
  - { name: trainId, type: "id", required: true }
  - { name: reading, type: "SensorReading", required: true }
sources: [FR-032]
open_questions: []
---

# UnitAlarmRaised

A monitored unit's reading left its safe range.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | domain-event | The cab, the display and the history react. | a call | common practice |
