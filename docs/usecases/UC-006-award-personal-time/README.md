---
id: UC-006
uid: 01a2ab13-3fe4-728a-9aa1-d86801750cab
type: usecase
title: Award personal time
level: user-goal
actor: Manager
secondary_actors: []
contexts: [leave, people]
concepts: [Award, LeaveBalance, Employee]
extends:
needs: [UC-008, UC-009]
requirement: [REQ-008]
realises: [FR-012]
status: approved
---

# UC-006: Award personal time

## Goal

A manager gives a direct report extra personal time, within their limit.

**Trigger:** the manager wants to reward extra effort.

## Preconditions

- HR has set the manager's award limit (UC-008).

## Analysis

Award, LeaveBalance, Employee, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-006-analysis-class.puml) · [robustness](diagrams/uc-006-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `award(employeeId, hours, reason)` | 1, 2, 1a, 1b | the manager is signed in | an Award is added to the report's personal time balance; logged; past the limit or not a report: nothing changes | AC-006-01, AC-006-02, AC-006-03 |

## Design

In the leave hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-006-design-sequence.puml) · [design class diagram](diagrams/uc-006-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `award` | AwardTimeService | application | controller | the use case's one entry point behind `leave.AwardTime` |
| sign-in | leave.Identity | port | mechanism: sign-in | decided once in the hexagons page |
| `managerOf(employee)` | leave.Directory | port | indirection | another context's data, through its port |
| the time | leave.Clock | port | mechanism: the time | decided once in the hexagons page |
| keeping | leave.Balances | port | mechanism: keeping | decided once in the hexagons page |
| `award(by, hours, limit)` | LeaveBalance | domain | information expert | it holds the state the step changes or reads |
| logging | leave.AuditLog | port | mechanism: logging | decided once in the hexagons page |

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

1. The manager chooses a direct report and the hours to award, with a reason.
2. The system adds the award to the report's personal time balance, logs it and e-mails the report.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-006-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. The manager chooses a direct report and "] --> S2
  S2["2. The system adds the award to the report'"]
```

## Extensions

- **1a.** The hours would take the year's awards to that report past the manager's limit: the system refuses, saying how much is left. (RULE-004)
- **1b.** The person is not their direct report: the system refuses. (RULE-003)

## Postconditions

- On success: the report's personal time balance includes the award.
- On any failure: nothing changes.

## Business rules

- RULE-004.

## Acceptance criteria

In [UC-006.feature](UC-006.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
