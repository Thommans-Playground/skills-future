---
id: UC-004
uid: 01a2abe0-33d7-7103-a516-63cb9db84033
type: usecase
title: See my leave
level: user-goal
actor: Employee
secondary_actors: [PortalSignOn]
contexts: [leave, leave-policy, staff]
concepts: [LeaveRequest, LeaveBalance, BalanceEntry, LeaveType, LeavePolicy, RuleBreach, Employee]
extends:
needs: [UC-001]
requirement: [REQ-001, REQ-004]
realises: [FR-009, FR-010, NFR-007]
status: approved
---

# UC-004: See my leave

## Goal

The employee sees how much of each leave type they have left and every request of theirs in the window, with its
status, without knowing the policy.

**Trigger:** the employee opens "My leave".

## Preconditions

- The employee is signed in and `Active`.

## Analysis

Diagrams: [analysis class diagram](diagrams/uc-004-analysis-class.puml) · [robustness](diagrams/uc-004-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `viewMyLeave(year, leaveType, status)` | 1, 3 | the employee is signed in | none: for the year asked (this year if none), each leave type's entitlement, adjustments and awards, days used, days waiting and days left; the employee's requests from the first day of the previous calendar year that match the filters, newest first, with RuleBreach messages for `RuleRefused` ones | AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06 |

## Design

In the [leave hexagon](../../architecture/hexagons.md#leave). Diagrams: [design sequence](diagrams/uc-004-design-sequence.puml) ·
[design class diagram](diagrams/uc-004-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `viewMyLeave` | `SeeMyLeaveService` | application | controller | it is the use case |
| show only one's own leave | `AccessPolicy` | domain | mechanism: who may do what | NFR-007 |
| know who is asking | `staff.SignedInUser` | port | mechanism: sign-in | |
| work out days left per leave type | `BalanceCalculator` | domain | information expert | it combines entitlement, entries and requests |
| read the entitlement for the employee's site | `leave.RulesCheck` | port | indirection | leave-policy owns the yearly entitlement rule |
| find the requests in the window | `leave.LeaveRequests` | port | mechanism: keeping | |
| hold the window's first day | `LeavePeriod` and RULE-003 | domain | information expert | the same window as the request check |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing: a read |
| What else runs at the same time? | the employee's own submit or cancel, a manager's decision, an HR adjustment or award: the page shows what is committed at the moment it reads; a request being decided appears with its old status until the decision commits |
| How consistent is it? | one read, at one moment |
| What if a part crashes mid-way? | nothing changes; the page can be reloaded |
| What does the actor see while waiting? | the page at once |
| What does it cost? | one query per page; no cache |
| Pattern and decision | Read Model, because the page needs a shape (days left per type) no single record has |

## Main success scenario

1. The employee opens "My leave".
2. The system shows, for this year, each leave type with its entitlement, adjustments and awards, days used, days
   waiting for a decision and days left; and below, their requests from the first day of last year, newest first, each
   with its type, days, status and, for one the rules refused, the reason.
3. The employee filters by leave type, status or year. The system shows the matching requests and that year's
   balances.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-004-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. Open My leave"] --> S2["2. Balances and requests"]
  S2 --> S3["3. Filter by type, status, year"]
  S2 -- "2a. no requests" --> E2a["You have no leave requests yet."]
  S3 -- "3a. a year outside the window" --> E3a["Not offered"]
```

## Extensions

- **2a.** The employee has no requests in the window: the balances are shown, with "You have no leave requests yet."
- **3a.** A year before last year, or more than one year ahead, is asked for: it is not offered; asked directly, the
  system shows this year.
- **3b.** No request matches the filters: "No requests match."

### At any step

- **\*a.** The portal session has ended: sent to the portal's sign-in, and back to "My leave".

## Postconditions

- On success: nothing has changed.
- On any failure: nothing has changed.

## Business rules

- RULE-003 Request window (the same first day of the window).
- This use case changes no state, so it has no state diagram.

## Acceptance criteria

In [UC-004.feature](UC-004.feature).

## Open questions

- OPEN-010: how long requests older than the window are kept, though they are not shown

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting point: nothing exists for UC-004; start from step 1? | yes | assumed, not asked: yes |
| 2026-12-25 | Find by what you set: filter by leave type, status and year? | yes | assumed, not asked: yes, AC-004-03 |
| 2026-12-25 | Show days waiting for a decision apart from days used? | yes | assumed, not asked: yes |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-004 first? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve UC-004? | yes | not asked: left draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
