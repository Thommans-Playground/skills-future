---
id: UC-003
uid: 01a2ab13-3fe3-7535-90dc-225f356e03aa
type: usecase
title: Withdraw or cancel a request
level: user-goal
actor: Employee
secondary_actors: []
contexts: [leave]
concepts: [LeaveRequest, LeaveBalance]
extends:
needs: [UC-001]
requirement: [REQ-013]
realises: [FR-017]
status: approved
---

# UC-003: Withdraw or cancel a request

## Goal

An employee takes back a pending request, or cancels approved leave that has not started.

**Trigger:** plans change.

## Preconditions

- The employee has a Pending or Approved request (UC-001).

## Analysis

LeaveRequest, LeaveBalance, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-003-analysis-class.puml) · [robustness](diagrams/uc-003-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `withdraw(requestId)` | 1, 2, 3 | the request is the employee's | the request is Withdrawn; logged; `request.cancelled` sent | AC-003-01 |
| `cancel(requestId)` | 1a, 1b | the request is the employee's | the request is Cancelled and the balance restored; started leave: nothing changes | AC-003-02, AC-003-03 |

## Design

In the leave hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-003-design-sequence.puml) · [design class diagram](diagrams/uc-003-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `withdraw`, `cancel` | ManageMyRequestsService | application | controller | the use case's one entry point behind `leave.ManageMyRequests` |
| sign-in | leave.Identity | port | mechanism: sign-in | decided once in the hexagons page |
| keeping | leave.Requests | port | mechanism: keeping | decided once in the hexagons page |
| `withdraw(by)` | LeaveRequest | domain | information expert | it holds the state the step changes or reads |
| logging | leave.AuditLog | port | mechanism: logging | decided once in the hexagons page |
| telling people | leave.Notifications | port | mechanism: telling people | decided once in the hexagons page |
| the time | leave.Clock | port | mechanism: the time | decided once in the hexagons page |
| `cancel(by, today)` | LeaveRequest | domain | information expert | it holds the state the step changes or reads |
| `release(hours)` | LeaveBalance | domain | information expert | it holds the state the step changes or reads |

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

1. The employee opens their requests and chooses a Pending one.
2. The employee withdraws it.
3. The system records it as Withdrawn and tells the manager it no longer needs them.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-003-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [state](diagrams/uc-003-state.puml)

```mermaid
flowchart TD
  S1["1. The employee opens their requests and ch"] --> S2
  S2["2. The employee withdraws it."] --> S3
  S3["3. The system records it as Withdrawn and t"]
```

## Extensions

- **1a.** They choose an Approved request that has not started and cancel it: the system records it as Cancelled, restores the balance and e-mails the manager.
- **1b.** The approved leave has started: the system says it can no longer be cancelled. (RULE-007)

## Postconditions

- On success: the request is Withdrawn or Cancelled; a cancelled request's hours are back in the balance.
- On any failure: nothing changes.

## Business rules

- RULE-007.

## Acceptance criteria

In [UC-003.feature](UC-003.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
