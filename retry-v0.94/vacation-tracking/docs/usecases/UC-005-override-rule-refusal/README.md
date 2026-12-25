---
id: UC-005
uid: 01a2abe0-33d8-7d6f-a5f5-96250ed9910e
type: usecase
title: Override a rule refusal
level: user-goal
actor: HR clerk or system administrator
secondary_actors: [PortalSignOn, CompanyEmail]
contexts: [leave, staff, audit]
concepts: [LeaveRequest, Override, RuleBreach, Employee, ActivityLogEntry, LeaveRequestStatusChanged]
extends:
needs: [UC-001]
requirement: [REQ-007, REQ-009]
realises: [FR-018, FR-004, FR-005, FR-013, FR-014, FR-021, NFR-007]
status: approved
---

# UC-005: Override a rule refusal

## Goal

A request the rules refused goes on as if they had accepted it, with the reason for the exception on record.

**Trigger:** an employee asks HR to let a refused request through, or HR sees it in the list of refused requests.

## Preconditions

- The HR clerk or system administrator is signed in and holds that role.

## Analysis

Diagrams: [analysis class diagram](diagrams/uc-005-analysis-class.puml) · [robustness](diagrams/uc-005-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `listRefusedRequests(employee)` | 1 | the actor is an HR clerk or system administrator | none: `RuleRefused` requests, of the employee if named, newest first, each with its RuleBreach messages | AC-005-01 |
| `overrideRefusal(requestId, reason)` | 3 | the request is `RuleRefused` | an Override is set on the request; it is `Pending` with the employee's approving manager as approver, or `Approved` when the employee needs no approval; an ActivityLogEntry with the reason is added; a LeaveRequestStatusChanged is recorded in the outbox | AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07, AC-005-08 |

## Design

In the [leave hexagon](../../architecture/hexagons.md#leave). Diagrams: [design sequence](diagrams/uc-005-design-sequence.puml) ·
[design class diagram](diagrams/uc-005-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the operations | `OverrideRefusalService` | application | controller | it is the use case |
| allow only HR clerks and administrators, never on their own request | `AccessPolicy` and `LeaveRequest.override` | domain | mechanism: who may do what | RULE-005 |
| refuse an override of a request not `RuleRefused`, or with a short reason | `LeaveRequest.override(by, role, reason, needsApproval, approver)` | domain | information expert | it holds its status |
| make the override | `Override` made by `LeaveRequest` | domain | creator | |
| find the approver and mark | `leave.StaffDirectory` | port | indirection | staff owns them |
| keep it under the employee's lock | `leave.LeaveRequests` | port | mechanism: two edits at once | the employee's own submits count this request once it is `Pending` |
| log with the reason | `audit.ActivityLog` | port | mechanism: history | REQ-007: each override is logged |
| tell the manager or the employee | outbox, then `leave.Mailer` | port | mechanism: sending | |
| report a refusal | `Refused(code, message)` | application | mechanism: refusals | |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | the per-employee lock, for the save |
| What else runs at the same time? | the employee submitting another request (UC-001): once overridden, this request's days count for RULE-001 and RULE-002, so the lock orders them; a second HR clerk overriding the same request: the version lets one win, the other sees "This request has just changed. Look again."; the HR feed changing the employee's approver (UC-009): the override reads the approver at its own moment |
| How consistent is it? | one transaction |
| What if a part crashes mid-way? | nothing is half saved |
| What does the actor see while waiting? | the answer at once |
| What does it cost? | nothing extra |
| Pattern and decision | none |

## Main success scenario

1. The HR clerk opens "Refused by the rules", optionally for one employee. The system lists the `RuleRefused`
   requests with their reasons.
2. The HR clerk opens one. The system shows the request and each rule it broke.
3. The HR clerk overrides it, giving a reason.
4. The system records the override, sets the request `Pending` with the employee's approving manager as approver,
   logs it with the reason, and e-mails the manager a link to decide it.
5. The system shows "Overridden. Sent to <manager> for approval."

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-005-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[LeaveRequest lifecycle](../../ontology/leave/diagrams/leave-request-states.puml) ·
[this use case's state view](diagrams/uc-005-state.puml)

```mermaid
flowchart TD
  S1["1. Refused by the rules"] --> S2["2. Open one"]
  S2 --> S3["3. Override with a reason"]
  S3 --> S4["4. Pending with the manager, logged, e-mailed"]
  S4 --> S5["5. Overridden"]
  S3 -- "3a. reason too short" --> E3a["Give a reason of at least 10 characters."]
  S3 -- "3b. own request" --> E3b["You cannot do this."]
  S4 -- "4a. no approval needed" --> E4a["Approved; employee e-mailed"]
```

## Extensions

- **3a.** The reason is missing or shorter than 10 characters: "Give a reason of at least 10 characters."; nothing
  changes.
- **3b.** The request is the actor's own: "You cannot do this."; nothing changes.
- **3c.** The request is not `RuleRefused` (it is `Pending`, `Approved` or ended): "Only a request the rules refused
  can be overridden."; nothing changes.
- **4a.** The employee needs no approval: the request becomes `Approved`, is logged, and the employee is e-mailed.
- **4b.** The employee has no approving manager on record: "We cannot find this employee's approving manager." and
  nothing changes (OPEN-001).

### At any step

- **\*a.** The portal session has ended: sent to the portal's sign-in.
- **\*b.** The actor is neither HR clerk nor system administrator: "You cannot do this."
- **\*c.** Someone else changed the request a moment before: "This request has just changed. Look again."

## Postconditions

- On success: the request carries one Override, is `Pending` or `Approved`, and the log holds the reason.
- On any failure: the request stays `RuleRefused`.

## Business rules

- RULE-005 Override with a reason, never one's own; RULE-004 (the approver); RULE-008.

## Acceptance criteria

In [UC-005.feature](UC-005.feature).

## Open questions

- OPEN-001: which manager approves when an employee has several

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting point: nothing exists for UC-005; start from step 1? | yes | assumed, not asked: yes |
| 2026-12-25 | After an override, does the request still go to the manager? | yes, as if the rules had accepted it | assumed, not asked: yes (as in the requirements' Asked table) |
| 2026-12-25 | Shortest reason? | 10 characters | assumed, not asked: 10 characters |
| 2026-12-25 | Examples under REQ-007: a negative balance for an emergency, an override of a withdrawn request? | adopt both | assumed, not asked: adopt, AC-005-02 and AC-005-05 |
| 2026-12-25 | Find by what you set: can HR list refused requests by employee? | yes | assumed, not asked: yes, AC-005-01 |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-005 first? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve UC-005? | yes | not asked: left draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
