---
name: BalanceEntry
context: leave
type: entity
aggregate: LeaveBalance
status: approved
definition: "One change to a balance that is not a request: an HR adjustment or a manager's award, with its days and reason."
aliases: [adjustment, award]
relations:
  - { verb: is made by, to: Employee, from_count: "0..*", to_count: "1" }
attributes:
  - { name: id, type: EntryId, required: true }
  - { name: kind, type: "adjustment | award", required: true }
  - { name: days, type: "decimal, plus or minus; an award is plus", required: true }
  - { name: reason, type: text, required: true }
  - { name: by, type: EmployeeId, required: true }
  - { name: at, type: timestamp, required: true }
sources: [FR-016, FR-019]
open_questions:
  - "OPEN-004: the limits on awarded personal time"
---

# BalanceEntry

An HR clerk's correction or a manager's award. Entries are never changed: a mistake is put right by another entry.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | entity | Each has its own identity, so the log and the employee can point at it | a value object: an award must be found and explained later | common practice (a ledger line) |
| Aggregate root | LeaveBalance | its total must stay consistent with its entries in one save | | |

## Built as

Stored in table `lv_balance_entry` of the [leave data](../../architecture/data/leave.md); served by the [vacation-tracking API](../../architecture/api/vacation-tracking.md).
