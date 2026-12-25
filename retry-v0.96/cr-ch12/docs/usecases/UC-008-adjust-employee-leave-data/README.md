---
id: UC-008
uid: 01a2abe0-33dd-7a03-ba5e-a5e05702d084
type: usecase
title: Adjust an employee's leave data
level: user-goal
actor: HR clerk
secondary_actors: [PortalSignOn]
contexts: [leave, staff, audit]
concepts: [LeaveBalance, BalanceEntry, LeaveType, Employee, ActivityLogEntry]
extends:
needs: [UC-009]
requirement: [REQ-006, REQ-003, REQ-009]
realises: [FR-016, FR-017, FR-021, NFR-007]
status: approved
---

# UC-008: Adjust an employee's leave data

## Goal

An employee's balance or approval mark says what HR knows is right: a correction or carry-over is in the balance, or
the employee is marked as needing no manager approval, or no longer.

**Trigger:** HR learns a balance is wrong (a carry-over, a correction, a past mistake), or that an employee no longer
needs approval (or needs it again).

## Preconditions

- The HR clerk is signed in and holds that role.
- The employee is `Active` (UC-009 took them in).

## Analysis

Diagrams: [analysis class diagram](diagrams/uc-008-analysis-class.puml) · [robustness](diagrams/uc-008-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `findEmployeeLeave(nameOrNumber)` | 1 | the actor is an HR clerk | none: matching active employees; for the one chosen, each leave type's balance this year with its entries, and the approval mark | AC-008-01 |
| `adjustBalance(employee, leaveType, year, days, reason, adjustKey)` | 3 | the employee is `Active` and not the clerk | a BalanceEntry of kind `adjustment` (days above or below zero) is added to the LeaveBalance; an ActivityLogEntry with before and after is added | AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-07, AC-008-08, AC-008-09 |
| `setApprovalMark(employee, needsApproval)` | 3a | as above | the Employee's `needsApproval` is set; an ActivityLogEntry is added; requests already `Pending` stay with their approver | AC-008-06, AC-008-05, AC-008-07 |

## Design

In the [leave hexagon](../../architecture/hexagons.md#leave), passing the mark to the [staff hexagon](../../architecture/hexagons.md#staff).
Diagrams: [design sequence](diagrams/uc-008-design-sequence.puml) · [design class diagram](diagrams/uc-008-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the three operations | `AdjustLeaveDataService` | application | controller | it is the use case |
| allow only HR clerks, never on their own record | `AccessPolicy` | domain | mechanism: who may do what | |
| add the adjustment, refusing zero days, days not in half days, or no reason | `LeaveBalance.adjust(days, reason, by, key)` | domain | information expert, creator | the balance holds its entries |
| keep the balance, refusing a stale version | `leave.LeaveBalances` | port | mechanism: two edits at once | a manager's award or the employee's submit may run at the same time |
| set the mark on the employee | `leave.StaffDirectory`, answered by `staff.SetApprovalMark` | port | indirection | staff owns Employee |
| log each change | `audit.ActivityLog` | port | mechanism: history | |
| report a refusal | `Refused(code, message)` | application | mechanism: refusals | |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | the per-employee lock for an adjustment, so a submit's rules check sees the balance before or after, never half; nothing for the mark |
| What else runs at the same time? | the employee submitting (UC-001), which takes the same per-employee lock; a manager's award (UC-006) to the same balance: the version makes the later save look again; the nightly HR feed (UC-009) changing the same employee's site or approver: the mark is a separate field, so both stand |
| How consistent is it? | one transaction per change; the mark is saved in staff with its log entry, in the same process |
| What if a part crashes mid-way? | nothing is half saved; a retry with the same `adjustKey` gives the first result |
| What does the actor see while waiting? | the answer at once |
| What does it cost? | nothing extra |
| Pattern and decision | none |

## Main success scenario

1. The HR clerk finds the employee by name or employee number. The system shows each leave type's balance this year
   with its entries, and the approval mark.
2. The HR clerk chooses "Adjust" on a leave type.
3. The HR clerk enters the days to add (or, with a minus, to take away), in half days, and a reason, and saves.
4. The system adds the adjustment, logs it with the balance before and after, and shows the new balance.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-008-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[Employee lifecycle](../../ontology/staff/diagrams/employee-states.puml) ·
[this use case's state view](diagrams/uc-008-state.puml)

```mermaid
flowchart TD
  S1["1. Find the employee"] --> S2["2. Adjust a leave type"]
  S2 --> S3["3. Days and reason"]
  S3 --> S4["4. Added, logged, new balance"]
  S2 -- "3a. set or remove the mark" --> E3a["Mark saved, logged"]
  S3 -- "3b. wrong days or no reason" --> E3b["Message beside the field"]
  S1 -- "1a. no match" --> E1a["No active employee matches."]
```

## Extensions

- **1a.** No active employee matches: "No active employee matches <text>."
- **3a.** The HR clerk sets or removes the mark "needs no approval": the system saves it, logs it, and shows it.
  Requests already `Pending` stay with their approver; requests submitted afterwards follow the new mark.
- **3b.** The days are zero or not in half days, or there is no reason: a message beside the field; nothing changes.
- **3c.** The employee is the HR clerk themselves: "You cannot change your own leave data."; nothing changes.
- **3d.** The adjustment would leave the balance below zero: the system saves it and warns "<employee> now has <n>
  days left." (an employee can owe days after a correction; RULE-001 refuses only new requests).

### At any step

- **\*a.** The portal session has ended: sent to the portal's sign-in.
- **\*b.** The actor is not an HR clerk: "You cannot do this."
- **\*c.** The balance changed a moment before: "This balance has just changed. Look again."
- **\*d.** The same adjustment is submitted twice: the second has no further effect.

## Postconditions

- On success: one adjustment entry, or the new mark, and one log entry.
- On any failure: the balance and mark are as they were.

## Business rules

- RULE-008 Every change logged; RULE-001 is checked on requests, not on adjustments.

## Acceptance criteria

In [UC-008.feature](UC-008.feature).

## Open questions

- OPEN-003: whether HR's own records, rather than the old data, set the opening balances
- OPEN-002: who decides who needs no approval

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting point: nothing exists for UC-008; start from step 1? | yes | assumed, not asked: yes |
| 2026-12-25 | May an adjustment leave a balance below zero? | yes, with a warning | assumed, not asked: yes, with a warning |
| 2026-12-25 | When the mark changes, do waiting requests move? | no, they stay with their approver | assumed, not asked: no |
| 2026-12-25 | Find by what you set: find employees by name or number? | yes | assumed, not asked: yes, AC-008-01 |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-008 first? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve UC-008? | yes | not asked: left draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
