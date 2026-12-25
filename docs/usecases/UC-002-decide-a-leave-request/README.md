---
id: UC-002
uid: 01a2ab13-3fe2-789c-965d-fd9594b9a8ab
type: usecase
title: Decide a leave request
level: user-goal
actor: Manager
secondary_actors: []
contexts: [leave, people]
concepts: [LeaveRequest, LeaveBalance, Employee]
extends:
needs: [UC-001]
requirement: [REQ-003, REQ-005, REQ-016]
realises: [FR-005, FR-009, FR-020, NFR-003]
status: approved
---

# UC-002: Decide a leave request

## Goal

A manager approves or refuses a direct report's pending request, knowing who else is away.

**Trigger:** the manager gets the approval e-mail, or opens their team's requests.

## Preconditions

- A direct report has a Pending request (UC-001).

## Analysis

LeaveRequest, LeaveBalance, Employee, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-002-analysis-class.puml) · [robustness](diagrams/uc-002-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `pendingForMe()` | 1, 2 | the manager is signed in | nothing changes; their reports' pending requests and who else is away are returned, without sick leave's category | AC-002-04, AC-002-05 |
| `decide(requestId, approve, reason)` | 3, 4, 3a-3c | the request exists | the request is Approved (balance reduced) or Refused with the reason; logged; `request.decided` sent; another manager or a request not Pending: nothing changes | AC-002-01, AC-002-02, AC-002-03, AC-002-06, AC-002-07 |

## Design

In the leave hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-002-design-sequence.puml) · [design class diagram](diagrams/uc-002-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `pendingForMe`, `decide` | DecideRequestService | application | controller | the use case's one entry point behind `leave.DecideRequest` |
| sign-in | leave.Identity | port | mechanism: sign-in | decided once in the hexagons page |
| `reportsOf(manager)` | leave.Directory | port | indirection | another context's data, through its port |
| keeping | leave.Requests | port | mechanism: keeping | decided once in the hexagons page |
| who may see what | Visibility | domain | mechanism: who may see what | decided once in the hexagons page |
| `managerOf(employee)` | leave.Directory | port | indirection | another context's data, through its port |
| `decide(by, approve, reason)` | LeaveRequest | domain | information expert | it holds the state the step changes or reads |
| `book(hours)` | LeaveBalance | domain | information expert | it holds the state the step changes or reads |
| logging | leave.AuditLog | port | mechanism: logging | decided once in the hexagons page |
| telling people | leave.Notifications | port | mechanism: telling people | decided once in the hexagons page |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | one request, and its balance when it changes, for one save |
| How consistent is it? | one transaction for the change, its log entry and its outbox event (shared mechanisms: keeping, logging, telling people) |
| What if a part crashes mid-way? | nothing half-saved; an e-mail not yet sent goes when the sender runs again |
| What does the actor see while waiting? | nothing worth noting: each step is quick |
| What does it cost? | nothing worth noting |
| Pattern and decision | transactional outbox; technology waits for OPEN-007 |

## Main success scenario

1. The manager opens their team's pending requests.
2. The system lists each pending request of their direct reports, with who else in the team is away on those dates, never showing that leave is sick leave.
3. The manager approves a request.
4. The system records it as Approved, reduces the balance and e-mails the employee.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-002-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [state](diagrams/uc-002-state.puml)

```mermaid
flowchart TD
  S1["1. The manager opens their team's pending r"] --> S2
  S2["2. The system lists each pending request of"] --> S3
  S3["3. The manager approves a request."] --> S4
  S4["4. The system records it as Approved, reduc"]
```

## Extensions

- **3a.** The manager refuses it: they give a reason; the system records it as Refused and e-mails the employee with the reason.
- **3b.** The request is not their direct report's: the system says it is not theirs to decide. (RULE-003)
- **3c.** The employee withdrew it meanwhile: the system says it is no longer pending.

## Postconditions

- On success: the request is Approved or Refused, and the employee is told.
- On any failure: the request stays Pending.

## Business rules

- RULE-003, RULE-005.

## Acceptance criteria

In [UC-002.feature](UC-002.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
