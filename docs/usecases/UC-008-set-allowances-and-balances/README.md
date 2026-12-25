---
id: UC-008
uid: 01a2ab13-3fe5-7131-8fc5-a8928d6b1e77
type: usecase
title: Set allowances and balances
level: user-goal
actor: HR clerk
secondary_actors: []
contexts: [leave, people]
concepts: [LeaveBalance, Employee]
extends:
needs: [UC-009]
requirement: [REQ-011, REQ-008]
realises: [FR-015]
status: approved
---

# UC-008: Set allowances and balances

## Goal

HR sets each employee's yearly allowances, corrects balances, and sets managers' award limits.

**Trigger:** a new year, a new employee, or a mistake.

## Preconditions

- The employee exists (UC-009).

## Analysis

LeaveBalance, Employee, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-008-analysis-class.puml) · [robustness](diagrams/uc-008-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `setAllowance(employeeId, category, year, hours, reason)` | 1, 2, 3, 2b | the person is an HR clerk | the balance's allowance is set; logged | AC-008-01, AC-008-03 |
| `setAwardLimit(managerId, hours)` | 2a | the person is an HR clerk | the manager's award limit is set; logged | AC-008-02 |

## Design

In the leave hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-008-design-sequence.puml) · [design class diagram](diagrams/uc-008-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `setAllowance`, `setAwardLimit` | ManageBalancesService | application | controller | the use case's one entry point behind `leave.ManageBalances` |
| sign-in | leave.Identity | port | mechanism: sign-in | decided once in the hexagons page |
| keeping | leave.Balances | port | mechanism: keeping | decided once in the hexagons page |
| `setAllowance(hours)` | LeaveBalance | domain | information expert | it holds the state the step changes or reads |
| logging | leave.AuditLog | port | mechanism: logging | decided once in the hexagons page |
| `setAwardLimit(manager, hours)` | leave.Directory | port | indirection | another context's data, through its port |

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

1. The clerk opens an employee's leave.
2. The clerk sets the allowance for a category and year, with a reason.
3. The system saves the balance and logs the change.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-008-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. The clerk opens an employee's leave."] --> S2
  S2["2. The clerk sets the allowance for a categ"] --> S3
  S3["3. The system saves the balance and logs th"]
```

## Extensions

- **2a.** The clerk sets a manager's award limit: the system saves it on the employee.
- **2b.** The allowance would leave the balance below what is already booked: the system warns and saves only if the clerk confirms.

## Postconditions

- On success: the balance shows the new allowance; the log shows who and why.
- On any failure: nothing changes.

## Business rules

- none.

## Acceptance criteria

In [UC-008.feature](UC-008.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
