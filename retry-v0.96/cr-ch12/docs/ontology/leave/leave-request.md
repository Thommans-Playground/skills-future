---
name: LeaveRequest
context: leave
type: aggregate-root
status: approved
definition: "An employee's ask for one LeaveType over one LeavePeriod, with its rules result, the manager's decision and its status."
aliases: [request, leave application]
not_to_be_confused_with:
  - { name: LeaveBalance, because: "the balance is how much leave is left; a request uses it but does not hold it" }
relations:
  - { verb: is for, to: Employee, from_count: "0..*", to_count: "1" }
  - { verb: covers, to: LeavePeriod, from_count: "1", to_count: "1", kind: composition }
  - { verb: is of, to: LeaveType, from_count: "0..*", to_count: "1" }
  - { verb: waits for, to: Employee, from_count: "0..*", to_count: "0..1" }
  - { verb: is refused by, to: RuleBreach, from_count: "1", to_count: "0..*" }
  - { verb: is decided by, to: ManagerDecision, from_count: "1", to_count: "0..1", kind: composition }
  - { verb: is let through by, to: Override, from_count: "1", to_count: "0..1", kind: composition }
attributes:
  - { name: id, type: RequestId, required: true }
  - { name: employee, type: EmployeeId, required: true }
  - { name: leaveType, type: LeaveType, required: true }
  - { name: period, type: LeavePeriod, required: true }
  - { name: days, type: decimal, required: true }
  - { name: status, type: "Pending | RuleRefused | Approved | Refused | Withdrawn | Cancelled", required: true }
  - { name: approver, type: EmployeeId, required: false }
  - { name: submittedAt, type: timestamp, required: true }
  - { name: pendingSince, type: date, required: false }
  - { name: lastRemindedOn, type: date, required: false }
  - { name: submitKey, type: uuid, required: true }
  - { name: version, type: integer, required: true }
sources: [FR-001, FR-002, FR-003, FR-004, FR-005, FR-006, FR-007, FR-008, FR-009, FR-011, FR-012, FR-014, FR-015, FR-018, FR-026, FR-027]
life_out: [change]
open_questions:
  - "OPEN-005: is sick leave asked for ahead, recorded after, or both"
  - "OPEN-008: may someone approve for an absent manager"
---

# LeaveRequest

The heart of the application: what an employee asks for, and everything that happens to that ask until it is
approved, refused, withdrawn or cancelled. The rules' result, the manager's decision and any override are kept on the
request, so its whole story is in one place.

The employee never edits a submitted request: to change it, they withdraw it and ask again (see the Asked table in
[leave requests](../../requirements/leave-requests.md)). So no use case changes a request's dates or type, which is
why `life_out: [change]`. Its status still changes, through the moves below.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | It has its own identity and lifecycle, and is decided as one unit | an entity under Employee: an employee's whole history would be locked for each request | HR time-off modules (a time-off or absence request as its own record); SAP HCM absence records, unverified |
| Aggregate root | LeaveRequest | The rules result, decision and override must stay consistent with the status in one save | the balance in the same aggregate: two requests of one employee would lock each other; the balance is read, not written | common practice |
| Balance used | computed from the employee's Pending and Approved requests, not written on LeaveBalance | no transaction ever spans two aggregates | writing a booking entry on LeaveBalance: needs two aggregates in one save | VBench only: the one-aggregate-per-transaction rule |

## Built as

Stored in table `lv_leave_request` of the [leave data](../../architecture/data/leave.md); served by the [vacation-tracking API](../../architecture/api/vacation-tracking.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/leave-request-states.puml) draws from it.

### States

| State | Means | Ends here? |
|---|---|---|
| `Pending` | the rules accepted it; it waits for the approving manager | no |
| `RuleRefused` | the rules refused it; it waits only for a possible override | no |
| `Approved` | approved by the manager, by an override for staff who need no approval, or at once because no approval is needed | no |
| `Refused` | the manager refused it | yes |
| `Withdrawn` | the employee took it back while it was `Pending` | yes |
| `Cancelled` | the employee cancelled it after approval, before its first day | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | submit | employee | the rules accept it (RULE-001, RULE-002, RULE-003, policy rules); the employee needs approval | `Pending` | approver set; manager e-mailed | FR-002, FR-004, FR-013 |
| (new) | submit | employee | the rules accept it; the employee needs no approval | `Approved` | employee e-mailed | FR-005, FR-014 |
| (new) | submit | employee | the rules refuse it | `RuleRefused` | each RuleBreach kept and shown | FR-003 |
| `RuleRefused` | override | HR clerk or system administrator | a reason is given; not their own request (RULE-005) | `Pending` | approver set; manager e-mailed | FR-018 |
| `RuleRefused` | override | HR clerk or system administrator | as above; the employee needs no approval | `Approved` | employee e-mailed | FR-018, FR-005 |
| `Pending` | approve | approving manager | they are the request's approver; not their own (RULE-004) | `Approved` | employee e-mailed | FR-007 |
| `Pending` | refuse | approving manager | as above | `Refused` | employee e-mailed | FR-007 |
| `Pending` | withdraw | employee | it is theirs (RULE-007) | `Withdrawn` | manager's waiting list updated; employee e-mailed | FR-011, FR-014 |
| `Pending` | employee left | HR feed | the employee is `Left` | `Withdrawn` | manager's waiting list updated | FR-023 |
| `Pending` | manager changed | HR feed | the employee's approving manager changed | `Pending` | approver set to the new manager; new manager e-mailed | FR-023 |
| `Approved` | cancel | employee | it is theirs; today is before its first day (RULE-007) | `Cancelled` | days return to the balance; employee e-mailed | FR-012, FR-014 |

### Refused moves

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Approved`, `Refused`, `Withdrawn`, `Cancelled` | approve, refuse | refuses: "This request is no longer waiting for a decision."; it stays as it was | AC-002-05, AC-003-06 |
| `Approved` | withdraw | refuses: "This request is already approved. Cancel it instead."; it stays `Approved` | AC-003-03 |
| `Approved`, on or after its first day | cancel | refuses: "Leave that has started cannot be cancelled. Ask HR to correct it."; it stays `Approved` | AC-003-04 |
| `Pending`, `Approved` | override | refuses: "Only a request the rules refused can be overridden."; it stays as it was | AC-005-05 |
