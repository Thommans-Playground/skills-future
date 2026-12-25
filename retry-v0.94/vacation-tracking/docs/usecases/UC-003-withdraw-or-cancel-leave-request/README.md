---
id: UC-003
uid: 01a2abe0-33d6-745b-871b-dec963b9963f
type: usecase
title: Withdraw or cancel a leave request
level: user-goal
actor: Employee
secondary_actors: [PortalSignOn, CompanyEmail]
contexts: [leave, audit]
concepts: [LeaveRequest, LeaveBalance, ActivityLogEntry, LeaveRequestStatusChanged]
extends:
needs: [UC-001]
requirement: [REQ-013]
realises: [FR-011, FR-012, FR-014, FR-021]
status: approved
---

# UC-003: Withdraw or cancel a leave request

## Goal

The employee has taken back a request their plans no longer need: withdrawn while it waited, or cancelled after
approval and before it started. Its days are free again.

**Trigger:** the employee's plans change.

## Preconditions

- The employee is signed in and has the request in "My leave" (UC-004).

## Analysis

Diagrams: [analysis class diagram](diagrams/uc-003-analysis-class.puml) · [robustness](diagrams/uc-003-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `withdrawLeaveRequest(requestId)` | 3 | the request is the employee's | the request is `Withdrawn`; `approver` is cleared from the manager's waiting list; an ActivityLogEntry is added; a LeaveRequestStatusChanged is recorded in the outbox | AC-003-01, AC-003-03, AC-003-05, AC-003-06, AC-003-07, AC-003-08 |
| `cancelLeaveRequest(requestId)` | 3a | the request is the employee's | the request is `Cancelled`; its days count again in the balance; an ActivityLogEntry is added; a LeaveRequestStatusChanged is recorded | AC-003-02, AC-003-04, AC-003-05, AC-003-07 |

## Design

In the [leave hexagon](../../architecture/hexagons.md#leave). Diagrams: [design sequence](diagrams/uc-003-design-sequence.puml) ·
[design class diagram](diagrams/uc-003-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive withdraw and cancel | `TakeBackRequestService` | application | controller | it is the use case |
| allow it only on one's own request | `AccessPolicy` | domain | mechanism: who may do what | |
| withdraw only while `Pending`; cancel only while `Approved` before the first day | `LeaveRequest.withdraw(today)`, `LeaveRequest.cancel(today)` | domain | information expert | RULE-007 is the request's own guard |
| know today | `leave.Clock` | port | mechanism: the time | "before its first day" must be testable |
| keep the request under the employee's lock | `leave.LeaveRequests` | port | mechanism: two edits at once | a submit counting these days may run at the same time |
| log it | `audit.ActivityLog` | port | mechanism: history | |
| confirm to the employee | outbox, then `leave.Mailer` | port | mechanism: sending | FR-014 |
| report a refusal | `Refused(code, message)` | application | mechanism: refusals | |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | the per-employee lock, for the save only |
| What else runs at the same time? | the manager deciding the same request (UC-002): the first save wins, the other sees the request has changed; a new submit by the same employee (UC-001), which must see the freed days only after the cancel commits: the per-employee lock orders them; the reminder (UC-011), which must not remind about a request withdrawn a moment before |
| How consistent is it? | one transaction |
| What if a part crashes mid-way? | nothing is half saved; repeating the withdraw or cancel has no further effect |
| What does the actor see while waiting? | the answer at once |
| What does it cost? | nothing extra |
| Pattern and decision | none |

## Main success scenario

1. The employee opens a request in "My leave". The system offers "Withdraw" because it is `Pending`.
2. The employee chooses "Withdraw". The system asks "Withdraw this request? Your manager will no longer see it."
3. The employee confirms. The system sets it `Withdrawn`, logs it, and e-mails the employee a confirmation.
4. The system shows the request as withdrawn and the balance with its days free again.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-003-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[LeaveRequest lifecycle](../../ontology/leave/diagrams/leave-request-states.puml) ·
[this use case's state view](diagrams/uc-003-state.puml)

```mermaid
flowchart TD
  S1["1. Open a Pending request"] --> S2["2. Withdraw?"]
  S2 --> S3["3. Withdrawn, logged, e-mailed"]
  S3 --> S4["4. Days free again"]
  S1 -- "1a. it is Approved, not started" --> E1a["Cancel; Cancelled"]
  S1 -- "1b. Approved and started" --> E1b["Ask HR to correct it"]
  S3 -- "3a. changed meanwhile" --> E3a["No longer waiting; look again"]
```

## Extensions

- **1a.** The request is `Approved` and today is before its first day: the system offers "Cancel" instead; on
  confirmation it sets the request `Cancelled`, logs it, e-mails the employee, and the days are free again.
- **1b.** The request is `Approved` and has started: the system offers nothing; asked directly, it says "Leave that
  has started cannot be cancelled. Ask HR to correct it." and changes nothing.
- **1c.** The request is `Approved` and "Withdraw" is asked for directly: "This request is already approved. Cancel it
  instead."; nothing changes.
- **1d.** The request is `Refused`, `Withdrawn`, `Cancelled` or `RuleRefused`: nothing is offered.
- **2a.** The employee does not confirm: nothing changes.
- **3a.** The manager decided the request a moment before: the system shows "This request is no longer waiting for a
  decision." and the request as it now stands.

### At any step

- **\*a.** The portal session has ended: sent to the portal's sign-in; nothing changes.
- **\*b.** The request is not the employee's: "We could not find that request."
- **\*c.** The same withdraw or cancel arrives twice: the second has no further effect.

## Postconditions

- On success: the request is `Withdrawn` or `Cancelled`; its days no longer count against the balance; one log entry.
- On any failure: the request is as it was.

## Business rules

- RULE-007 Withdraw while waiting, cancel before it starts; RULE-008 Every change logged.

## Acceptance criteria

In [UC-003.feature](UC-003.feature).

## Open questions

None.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting point: nothing exists for UC-003; start from step 1? | yes | assumed, not asked: yes |
| 2026-12-25 | Ask the employee to confirm before withdrawing or cancelling? | yes | assumed, not asked: yes |
| 2026-12-25 | E-mail the manager when approved leave is cancelled? | no: not asked for; the waiting list and team view show it | assumed, not asked: no, left out |
| 2026-12-25 | May a RuleRefused request be withdrawn? | no: it waits only for an override, and changes nothing | assumed, not asked: no |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-003 first? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve UC-003? | yes | not asked: left draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
