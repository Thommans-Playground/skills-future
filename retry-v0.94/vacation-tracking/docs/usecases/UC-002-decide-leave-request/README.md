---
id: UC-002
uid: 01a2abe0-33d0-704b-9ec4-c0d8ced30757
type: usecase
title: Decide a leave request
level: user-goal
actor: Manager
secondary_actors: [PortalSignOn, CompanyEmail]
contexts: [leave, staff, audit]
concepts: [LeaveRequest, ManagerDecision, LeaveBalance, Employee, ActivityLogEntry, LeaveRequestStatusChanged]
extends:
needs: [UC-001]
requirement: [REQ-003, REQ-005]
realises: [FR-006, FR-007, FR-014, FR-021, NFR-003, NFR-007]
status: approved
---

# UC-002: Decide a leave request

## Goal

The approving manager has approved or refused a request waiting for them, and the employee has been told.

**Trigger:** the manager follows the link in the approval e-mail (UC-001 step 4), or opens "Waiting for me".

## Preconditions

- The manager is signed in through the portal.
- At least one request is `Pending` with them as approver.

## Analysis

Diagrams: [analysis class diagram](diagrams/uc-002-analysis-class.puml) · [robustness](diagrams/uc-002-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `listWaitingRequests()` | 1 | the manager is signed in | none: the `Pending` requests whose approver is the manager are returned, oldest first | AC-002-01 |
| `showRequest(requestId)` | 2 | | none: the request, the employee's balance of its leave type after it, and the employee's other requests that overlap its days are returned | AC-002-02, AC-002-06 |
| `decideLeaveRequest(requestId, outcome, comment)` | 3, 3a | the request is `Pending` with the manager as approver | a ManagerDecision is set on the request; its status is `Approved` or `Refused`; an ActivityLogEntry is added; a LeaveRequestStatusChanged is recorded in the outbox | AC-002-03, AC-002-04, AC-002-05, AC-002-07, AC-002-08, AC-002-09, AC-002-11 |

## Design

In the [leave hexagon](../../architecture/hexagons.md#leave). Diagrams: [design sequence](diagrams/uc-002-design-sequence.puml) ·
[design class diagram](diagrams/uc-002-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the three operations | `DecideRequestService` | application | controller | it is the use case |
| know who is deciding | `staff.SignedInUser` | port | mechanism: sign-in | |
| allow only the request's approver, never on their own request | `LeaveRequest.decide(by, outcome, comment)` with `AccessPolicy` | domain | mechanism: who may do what | RULE-004 is the request's own guard |
| refuse a decision on a request no longer `Pending` | `LeaveRequest.decide` | domain | information expert | it holds its status |
| make the decision | `ManagerDecision` made by `LeaveRequest` | domain | creator | the request contains its decision |
| keep the request, refusing a stale version | `leave.LeaveRequests` | port | mechanism: two edits at once | an employee may withdraw at the same moment |
| show the balance after the request | `BalanceCalculator` over `leave.LeaveBalances` | domain | information expert | it knows entitlement, entries and requests |
| log the decision | `audit.ActivityLog` | port | mechanism: history | |
| tell the employee | outbox, then `leave.Mailer` | port | mechanism: sending | |
| report a refusal | `Refused(code, message)` | application | mechanism: refusals | |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing held: the save checks the request's version |
| What else runs at the same time? | the employee withdrawing the same request (UC-003): whichever saves first wins, the other sees "This request is no longer waiting for a decision."; the nightly HR feed moving the request to a new approver (UC-009 step 4): the old approver's decision is refused as not theirs; the daily reminder (UC-011) reading the waiting list: it must not remind about a request decided a moment before, so it reads only committed `Pending` requests |
| How consistent is it? | one transaction: request, log entry, outbox row |
| What if a part crashes mid-way? | nothing is half saved; deciding again with the same outcome has no further effect |
| What does the actor see while waiting? | the answer at once |
| What does it cost? | nothing extra |
| Pattern and decision | none beyond the shared mechanisms |

## Main success scenario

1. The manager follows the e-mail link or opens "Waiting for me". The system shows the requests waiting for them,
   oldest first.
2. The manager opens one. The system shows the employee, leave type, days, the employee's balance after it, and any
   of the employee's other requests on those days.
3. The manager approves it, with a comment if they wish.
4. The system records the decision, sets the request `Approved`, logs it, and e-mails the employee.
5. The system shows "Approved. <employee> has been told." and the waiting list without it.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-002-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[LeaveRequest lifecycle](../../ontology/leave/diagrams/leave-request-states.puml) ·
[this use case's state view](diagrams/uc-002-state.puml)

```mermaid
flowchart TD
  S1["1. Waiting for me"] --> S2["2. Open a request"]
  S2 --> S3["3. Approve"]
  S3 --> S4["4. Approved, logged, employee e-mailed"]
  S4 --> S5["5. Approved, employee told"]
  S1 -- "1a. nothing waiting" --> E1a["Nothing is waiting for you."]
  S2 -- "2a. not theirs" --> E2a["We could not find that request."]
  S3 -- "3a. refuse" --> E3a["Refused, employee e-mailed with the comment"]
  S3 -- "3b. no longer waiting" --> E3b["No longer waiting for a decision"]
```

## Extensions

- **1a.** Nothing is waiting for the manager: the system shows "Nothing is waiting for you."
- **2a.** The request is not waiting for this manager (a forwarded link, or the HR feed moved it to a new approver):
  the system shows "We could not find that request."
- **3a.** The manager refuses it, with a comment if they wish: the system records the decision, sets it `Refused`,
  logs it, and e-mails the employee with the comment.
- **3b.** The request is no longer `Pending` (withdrawn, cancelled or already decided): the system shows "This request
  is no longer waiting for a decision." and changes nothing.
- **3c.** The comment is longer than 500 characters: "Keep the comment to 500 characters."; nothing is saved.

### At any step

- **\*a.** The portal session has ended: the manager is sent to the portal's sign-in, and back to the same request
  afterwards.
- **\*b.** The manager submits the same decision twice: the second has no further effect.

## Postconditions

- On success: the request is `Approved` or `Refused` with one ManagerDecision, one log entry, one e-mail on its way.
- On any failure: the request is as it was.

## Business rules

- RULE-004 Only the approver decides; RULE-008 Every change logged.

## Acceptance criteria

In [UC-002.feature](UC-002.feature).

## Open questions

- OPEN-008: may someone approve for an absent manager
- OPEN-001: which manager approves when an employee has several

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting point: nothing exists for UC-002; start from step 1? | yes | assumed, not asked: yes |
| 2026-12-25 | Show the employee's overlapping requests to the manager? | yes, their own requests on those days | assumed, not asked: yes; a team calendar is left out |
| 2026-12-25 | Examples under REQ-003: a refusal comment, a link to a withdrawn request? | adopt both | assumed, not asked: adopt, AC-002-04 and AC-002-05 |
| 2026-12-25 | Find by what you set: can the manager list past decisions? | no, not asked for | assumed, not asked: no |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-002 first? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve UC-002? | yes | not asked: left draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
