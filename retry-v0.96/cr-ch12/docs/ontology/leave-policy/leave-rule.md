---
name: LeaveRule
context: leave-policy
type: entity
aggregate: LeavePolicy
status: approved
definition: "One checkable condition of a LeavePolicy, of a known kind with its own values, in force from one date until it is retired."
aliases: [policy rule]
not_to_be_confused_with:
  - { name: RULE-001, because: "a RULE- record is an invariant of the model that never varies by site; a LeaveRule is policy data HR can change" }
relations:
  - { verb: applies to, to: LeaveType, from_count: "0..*", to_count: "0..1" }
attributes:
  - { name: id, type: RuleId, required: true }
  - { name: kind, type: "yearly entitlement | lowest balance | notice | most days in one request | closed period | award limit", required: true }
  - { name: values, type: "per kind, such as 20 days, 5 working days, 2026-12-24 to 2026-12-31", required: true }
  - { name: leaveType, type: "LeaveType, or all", required: true }
  - { name: inForceFrom, type: date, required: true }
  - { name: retiredFrom, type: date, required: false }
  - { name: plainWords, type: "text shown to the employee when it refuses", required: true }
sources: [FR-002, FR-003, FR-019, FR-020]
open_questions:
  - "OPEN-004: the figures of the award limits"
  - "OPEN-007: who keeps the leave rules"
---

# LeaveRule

The kinds are fixed in code; their values are HR's. A new kind of rule needs a release, a new value does not
(FR-020). Each rule carries the plain words shown when it refuses (FR-003).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | entity | It has its own identity: a refusal and the log name the rule that refused | a value object: a refusal could not say which rule, and when it was in force | DMN rule rows, unverified |
| Aggregate root | LeavePolicy | rules of one scope must be checked against each other when saved | | |
| Kinds fixed, values free | a fixed list of kinds, each with parameters | flexible enough for HR, testable for us | a general rule language: HR would need to program, and nobody could test every rule | Rules as Code, unverified |

## Built as

Stored in table `lp_leave_rule` of the [leave-policy data](../../architecture/data/leave-policy.md); served by the [vacation-tracking API](../../architecture/api/vacation-tracking.md).

## Lifecycle

The [state diagram](diagrams/leave-rule-states.puml) draws from this table.

### States

| State | Means | Ends here? |
|---|---|---|
| `Scheduled` | saved, in force from a later date | no |
| `InForce` | checked for every request submitted from its date | no |
| `Retired` | no longer checked for new requests; kept to explain old ones | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | add | HR clerk | in-force date after today | `Scheduled` | logged | FR-020 |
| (new) | add | HR clerk | in-force date today | `InForce` | logged | FR-020 |
| `Scheduled` | in-force date reached | timer | | `InForce` | | FR-020 |
| `Scheduled` | change | HR clerk | | `Scheduled` | logged with values before and after | FR-020 |
| `InForce` | retire | HR clerk | retire date today or later | `Retired` | logged; a changed value is a new rule added from the same date | FR-020 |
| `Scheduled` | retire | HR clerk | | `Retired` | logged | FR-020 |

### Refused moves

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `InForce` | change its values | refuses: "A rule in force cannot be changed. Retire it and add a new one from the date you want."; it stays `InForce` | AC-007-07 |
| `Retired` | change, retire | refuses: "This rule is retired."; it stays `Retired` | AC-007-07 |
