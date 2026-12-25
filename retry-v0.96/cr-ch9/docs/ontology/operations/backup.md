---
name: Backup
context: operations
type: aggregate-root
status: draft
definition: "A copy, taken at one moment, of the plans, routes, maintenance records, log, crew duties, staff pay details and pay runs, from which they can be restored."
aliases: []
not_to_be_confused_with: []
relations: 
  - { verb: "is taken from", to: Node, from_count: "0..*", to_count: "1" }
attributes: 
  - { name: backupId, type: "id", required: true }
  - { name: takenAt, type: "date-time", required: true }
  - { name: covers, type: "list of stores", required: true }
  - { name: restoredAt, type: "date-time, optional", required: true }
sources: [FR-053, NFR-023]
open_questions: 
  - "OPEN-016: how long a restore may take"
life_out: [change, remove]
---

# Backup

A copy, taken at one moment, of the plans, routes, maintenance records, log, crew duties, staff pay details and pay runs, from which they can be restored.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Taken and restored as a whole. | value-object: a backup is named and restored by ID | common practice |

## Built as

Stored in table `ops_backup` of the [operations data](../../architecture/data/operations.md); served by the [operations operations](../../architecture/api/operations.md), in the operations hexagon on the [hexagons page](../../architecture/hexagons.md).

Out of its life on purpose (assumed, in the usecase step): changing a backup (`change`), since a backup is a copy of one moment and is never edited; and removing one (`remove`), which waits for the retention rule (OPEN-015). Taking one is UC-014 *b; restoring one is UC-014 4c.
