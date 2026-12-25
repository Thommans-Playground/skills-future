---
id: UC-010
uid: 01a2ab13-3fe6-76e1-8def-53285ae736fa
type: usecase
title: Give a leave summary
level: user-goal
actor: Other system
secondary_actors: []
contexts: [leave]
concepts: [LeaveSummary, LeaveBalance, LeaveRequest]
extends:
needs: [UC-001]
requirement: [REQ-009]
realises: [FR-013]
status: approved
---

# UC-010: Give a leave summary

## Goal

Another internal system learns an employee's balances and approved leave ahead, without sick leave's category.

**Trigger:** another system needs to know who is away.

## Preconditions

- The calling system is known to the portal (NFR-002).

## Analysis

LeaveSummary, LeaveBalance, LeaveRequest, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-010-analysis-class.puml) · [robustness](diagrams/uc-010-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `summary(employeeId)` | 1, 2, 1a, 1b | the caller is known to the portal | nothing changes; a LeaveSummary is returned | AC-010-01, AC-010-02, AC-010-03 |

## Design

In the leave hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-010-design-sequence.puml) · [design class diagram](diagrams/uc-010-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `summary` | LeaveSummaryService | application | controller | the use case's one entry point behind `leave.LeaveSummaries` |
| sign-in | leave.Identity | port | mechanism: sign-in | decided once in the hexagons page |
| the time | leave.Clock | port | mechanism: the time | decided once in the hexagons page |
| keeping | leave.Balances | port | mechanism: keeping | decided once in the hexagons page |
| who may see what | Visibility | domain | mechanism: who may see what | decided once in the hexagons page |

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

1. The system asks for an employee's leave summary.
2. The leave system returns their balances and approved leave ahead, showing sick leave only as away.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-010-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. The system asks for an employee's leave "] --> S2
  S2["2. The leave system returns their balances "]
```

## Extensions

- **1a.** The employee is unknown: the service says so.
- **1b.** The caller is not known to the portal: the service refuses.

## Postconditions

- Nothing changes.

## Business rules

- RULE-005.

## Acceptance criteria

In [UC-010.feature](UC-010.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
