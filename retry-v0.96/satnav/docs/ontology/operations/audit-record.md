---
name: AuditRecord
context: operations
type: aggregate-root
status: draft
definition: "The kept record of one command, upload or operator decision: what, who, when and why."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "records", to: Telecommand, from_count: "0..1", to_count: "0..1" }
attributes:
  - { name: what, type: "text", required: true }
  - { name: who, type: "person or system", required: true }
  - { name: when, type: "time", required: true }
  - { name: why, type: "text", required: true }
sources: [FR-032, NFR-017]
life_out: [change, remove]
open_questions: []
---

# AuditRecord

The kept record of one command, upload or operator decision: what, who, when and why.

Audit records are never changed or removed (NFR-017): life_out: change, remove.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Each record stands alone and is never changed. |  | audit trail practice, general knowledge |

## Built as

Stored in table `ops_audit_record` of the [operations data](../../architecture/data/operations.md); its hexagon is Operations in [hexagons](../../architecture/hexagons.md).
