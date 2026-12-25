---
name: LeaveRequest
context: leave
type: aggregate-root
status: approved
definition: "One employee's request for leave of one category over a range of dates, and its decision."
relations:
  - { verb: is of, to: LeaveCategory, from_count: "0..*", to_count: "1" }
  - { verb: is made by, to: Employee, from_count: "0..*", to_count: "1" }
  - { verb: may carry, to: Override, from_count: "1", to_count: "0..1", kind: composition }
attributes:
  - { name: employee, type: Employee ID, required: true }
  - { name: category, type: LeaveCategory ID, required: true }
  - { name: firstDay, type: date, required: true }
  - { name: lastDay, type: date, required: true }
  - { name: hours, type: number, required: true }
  - { name: state, type: state, required: true }
  - { name: decidedBy, type: Employee ID, required: false }
  - { name: reason, type: text, required: false }
sources: [FR-001, FR-002, FR-003, FR-004, FR-005, FR-007, FR-011, FR-017, FR-020]
open_questions:
  - "OPEN-003: is sick leave requested ahead, or recorded after the fact?"
---

# LeaveRequest

What everything else is about. A refused request is kept, not deleted, so an override can approve it and the log stays whole.

## Lifecycle

### States

| State | Means | Ends here? |
|---|---|---|
| `Pending` | passed the rules, waiting for the manager | no |
| `Approved` | granted; the balance is reduced | no |
| `Refused` | refused by a rule or by the manager | no |
| `Withdrawn` | taken back by the employee before a decision | yes |
| `Cancelled` | approved, then cancelled before it started; the balance is restored | yes |
| `Taken` | its first day has passed | yes |

### Transitions

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | submit | employee | every rule passes (RULE-001, RULE-002), approval needed | `Pending` | the manager is e-mailed | FR-001, FR-004, FR-008 |
| (new) | submit | employee | every rule passes, no approval needed | `Approved` | balance reduced; employee e-mailed | FR-004, FR-009 |
| (new) | submit | employee | a rule fails | `Refused` | the failed rule is named | FR-002, FR-003 |
| `Pending` | approve | immediate manager | RULE-003 | `Approved` | balance reduced; employee e-mailed | FR-005, FR-009 |
| `Pending` | refuse | immediate manager | RULE-003, a reason given | `Refused` | employee e-mailed | FR-005, FR-009 |
| `Pending` | withdraw | employee | | `Withdrawn` | | FR-017 |
| `Pending` | waits too long | timer | longer than a set time (OPEN-006) | `Pending` | the manager is reminded | FR-018 |
| `Refused` | override | HR clerk | RULE-006 | `Approved` (or `Pending` if approval is needed) | logged with the reason | FR-011 |
| `Approved` | cancel | employee | RULE-007 | `Cancelled` | balance restored; manager e-mailed | FR-017 |
| `Approved` | first day passes | timer | | `Taken` | | FR-006 |

Every transition is logged (FR-010).

