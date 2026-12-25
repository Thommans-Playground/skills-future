---
id: UC-004
uid: 01a2ab13-3fe3-788e-b0f7-5e86be95d978
type: usecase
title: See my leave
level: user-goal
actor: Employee
secondary_actors: []
contexts: [leave]
concepts: [LeaveRequest, LeaveBalance]
extends:
needs: [UC-001]
requirement: [REQ-004]
realises: [FR-006]
status: approved
---

# UC-004: See my leave

## Goal

An employee sees their balances and their requests over time.

**Trigger:** an employee plans leave or checks a request.

## Preconditions

- The employee is signed in.

## Analysis

LeaveRequest, LeaveBalance, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-004-analysis-class.puml) · [robustness](diagrams/uc-004-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `myLeave()` | 1, 2, 2a | the employee is signed in | nothing changes; balances and requests since the start of last year are returned | AC-004-01, AC-004-02, AC-004-03 |

## Design

In the leave hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-004-design-sequence.puml) · [design class diagram](diagrams/uc-004-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `myLeave` | ViewLeaveService | application | controller | the use case's one entry point behind `leave.ViewLeave` |
| sign-in | leave.Identity | port | mechanism: sign-in | decided once in the hexagons page |
| the time | leave.Clock | port | mechanism: the time | decided once in the hexagons page |
| keeping | leave.Balances | port | mechanism: keeping | decided once in the hexagons page |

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

1. The employee opens their leave.
2. The system shows their balance in each category, and their requests from the start of the previous calendar year onwards, each with its status.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-004-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. The employee opens their leave."] --> S2
  S2["2. The system shows their balance in each c"]
```

## Extensions

- **2a.** They have no requests: the system shows their balances and says there are no requests yet.

## Postconditions

- Nothing changes.

## Business rules

- none.

## Acceptance criteria

In [UC-004.feature](UC-004.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
