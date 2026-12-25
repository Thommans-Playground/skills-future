---
name: LogEntry
context: operations
type: aggregate-root
status: approved
definition: "One line of the record of what happened: a system event, an operator's action, or a safety event such as a warning, stop, order or release, with who and when; never changed or removed."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "concerns", to: Node, from_count: "0..*", to_count: "0..1" }
attributes: 
  - { name: entryId, type: "id", required: true }
  - { name: at, type: "date-time", required: true }
  - { name: who, type: "person, role or system", required: true }
  - { name: what, type: "text", required: true }
  - { name: subject, type: "the record it concerns", required: true }
sources: [FR-030, FR-044, NFR-018]
open_questions: []
life_out: [change, remove]
---

# LogEntry

One line of the record of what happened: a system event, an operator's action, or a safety event such as a warning, stop, order or release, with who and when; never changed or removed.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Each entry is written alone and read by time and subject. | part of each record: the log must survive the records it describes | common practice: append-only audit log |
| Aggregate root | LogEntry | Saved alone, never changed (RULE-015). |  |  |

## Built as

Stored in table `ops_log_entry` of the [operations data](../../architecture/data/operations.md); served by the [operations operations](../../architecture/api/operations.md), in the operations hexagon on the [hexagons page](../../architecture/hexagons.md).

Out of its life on purpose: changing or removing an entry (`life_out: [change, remove]`), by NFR-018 and RULE-015.
