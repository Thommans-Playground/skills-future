---
name: WorkSpell
context: payroll
type: aggregate-root
status: draft
definition: "One unbroken spell of work a train crew member actually did, from signing on to signing off."
aliases: [shift worked]
not_to_be_confused_with:
  - { name: Route, because: "a route is a train's path and times; a work spell is a person's working time, and may cover several trains or none" }
relations:
  - { verb: "is worked by", to: StaffMember, from_count: "0..*", to_count: "1" }
attributes:
  - { name: staffNumber, type: "id", required: true }
  - { name: start, type: "time", required: true }
  - { name: end, type: "time, empty while open", required: false }
  - { name: closedBy, type: "the crew member, or the payroll officer who closed it", required: false }
sources: [FR-023, FR-024]
open_questions: ["OPEN-020: where and how crew sign on and off", "OPEN-021: a spell across midnight or a week's end"]
life_out: [change]
---

# WorkSpell

One unbroken spell of work a train crew member actually did, from signing on to signing off. Pay is worked out from
these (RULE-016), not from timesheets or the train's running times.

**Out of its life here:** change, beyond closing it, because who may correct a closed spell is not yet said
(OPEN-020).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Each spell is recorded on its own, at two moments hours apart. | entity under StaffMember: every sign-on would save the whole person | HR Open Standards time card, unverified |
| Aggregate root | WorkSpell | It is its own root: what must stay consistent is inside it. | | |

## Built as

Stored in table `py_work_spell` of the [payroll data](../../architecture/data/payroll.md); served by the [payroll-service API](../../architecture/api/payroll-service.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/work-spell-states.puml) and each use case's own state diagram
draw from it, and name the same states.

### States

| State | Means | Ends here? |
|---|---|---|
| `open` | the crew member has signed on and not yet signed off | no |
| `closed` | the spell has its end, and counts towards pay | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | sign on | train crew member | no open spell of theirs | `open` | | UC-009 step 2 |
| `open` | sign off | train crew member | | `closed` | hours shown | UC-009 step 5 |
| `open` | close with the end reported | payroll officer | end after start | `closed` | noted as closed by the payroll officer | UC-009 *b |

### Refused moves

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `open` | sign on again | refuses: "You are already signed on since <time>."; the spell stays `open` | AC-009-05 |
| (none open) | sign off | refuses: "You are not signed on."; nothing changes | AC-009-05 |
| `open` | close with an end before the start | refuses: "The end must be after the start."; the spell stays `open` | AC-009-03 |
