---
name: SystemTime
context: navigation
type: value-object
status: draft
definition: "The system's own timescale at a moment, with its offset from UTC, as broadcast in every navigation message."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: epoch, type: "time", required: true }
  - { name: offsetToUtc, type: "seconds", required: true }
sources: [FR-006]
open_questions: []
---

# SystemTime

The system's own timescale at a moment, with its offset from UTC, as broadcast in every navigation message.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A reading of a timescale is defined by its values. |  | GPS time and Galileo system time, unverified |
