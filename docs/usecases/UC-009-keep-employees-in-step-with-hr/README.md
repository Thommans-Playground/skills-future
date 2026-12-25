---
id: UC-009
uid: 01a2ab13-3fe6-7a3e-a880-ca1e2cf6f6ad
type: usecase
title: Keep employees in step with HR
level: user-goal
actor: HR systems
secondary_actors: []
contexts: [leave, people]
concepts: [Employee, Site, LeaveRequest]
extends:
needs: []
requirement: [REQ-010]
realises: [FR-014]
status: approved
---

# UC-009: Keep employees in step with HR

## Goal

Each employee's details, site and manager match HR's systems.

**Trigger:** HR's systems change, or the scheduled read runs.

## Preconditions

- HR's systems can be read (OPEN-007).

## Analysis

Employee, Site, LeaveRequest, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-009-analysis-class.puml) · [robustness](diagrams/uc-009-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `sync(changes)` | 1, 2, 1a, 2a, 2b | the feed has read HR's changes | employees are added or updated; leavers marked; their pending requests withdrawn or moved; logged | AC-009-01, AC-009-02, AC-009-03, AC-009-04 |

## Design

In the leave hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-009-design-sequence.puml) · [design class diagram](diagrams/uc-009-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `sync` | SyncEmployeesService | application | controller | the use case's one entry point behind `people.Employees` |
| HR data | people.EmployeeFeed | port | mechanism: HR data | decided once in the hexagons page |
| `applyChange(change)` | Employee | domain | information expert | it holds the state the step changes or reads |
| keeping | leave.Requests | port | mechanism: keeping | decided once in the hexagons page |
| `withdraw(by)` | LeaveRequest | domain | information expert | it holds the state the step changes or reads |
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

1. The HR feed reads the employees changed since the last read.
2. The system adds new employees and updates the site, manager and contact details of the others.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-009-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. The HR feed reads the employees changed "] --> S2
  S2["2. The system adds new employees and update"]
```

## Extensions

- **2a.** An employee has left: the system marks them as left; their pending requests are withdrawn.
- **2b.** A manager changes: pending requests move to the new manager, who is e-mailed.
- **1a.** HR's systems cannot be read: the system keeps what it has and records the failure.

## Postconditions

- On success: employees match HR's systems as of the read.
- On any failure: employees are as they were.

## Business rules

- none.

## Acceptance criteria

In [UC-009.feature](UC-009.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
