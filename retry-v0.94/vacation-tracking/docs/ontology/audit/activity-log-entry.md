---
name: ActivityLogEntry
context: audit
type: aggregate-root
status: approved
definition: "One record of one change made in the application: who, in which role, when, to which record, and the values before and after."
aliases: [audit entry, log entry, transaction]
relations:
  - { verb: is made by, to: Employee, from_count: "0..*", to_count: "0..1" }
attributes:
  - { name: id, type: EntryId, required: true }
  - { name: at, type: timestamp, required: true }
  - { name: actor, type: "EmployeeId, or the HR feed or a timer", required: true }
  - { name: role, type: text, required: true }
  - { name: action, type: text, required: true }
  - { name: record, type: "kind and ID of the record changed", required: true }
  - { name: before, type: json, required: false }
  - { name: after, type: json, required: false }
  - { name: reason, type: text, required: false }
sources: [FR-021, FR-022, NFR-008]
life_out: [change, remove]
open_questions:
  - "OPEN-010: how long the activity log is kept"
---

# ActivityLogEntry

The brief's "every transaction". Written in the same save as the change it records, never changed and never removed
(RULE-008), hence `life_out: [change, remove]`.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | It stands alone, is only added, and is searched on its own | an entity of each record: the log could not be searched across records | common practice (an append-only audit trail) |
| Aggregate root | ActivityLogEntry | each entry is complete on its own | | |
| Context | its own, generic | every context writes it the same way; nobody else reads it but HR and administrators | inside leave: staff and policy changes would need their own log | common practice |

## Built as

Stored in table `au_activity_log_entry` of the [audit data](../../architecture/data/audit.md); served by the [vacation-tracking API](../../architecture/api/vacation-tracking.md).
