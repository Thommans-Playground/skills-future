---
id: UC-001
uid: 01a2ab13-3fdd-730f-82eb-b6eefa64ed90
type: usecase
title: Request leave
level: user-goal
actor: Employee
secondary_actors: []
contexts: [leave, people]
concepts: [LeaveRequest, LeaveCategory, Site, Rule, LeaveBalance, Employee]
extends:
needs: [UC-007, UC-008, UC-009]
requirement: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-015]
realises: [FR-001, FR-002, FR-003, FR-004, FR-007, FR-008, FR-009, FR-010, FR-019, NFR-001, NFR-002]
status: approved
---

# UC-001: Request leave

## Goal

An employee asks for leave and learns at once whether the rules allow it, and whether their manager must approve.

**Trigger:** an employee wants time off.

## Preconditions

- The employee is signed in through the portal (NFR-002).
- Their categories, site rules and balances exist (UC-007, UC-008).

## Analysis

LeaveRequest, LeaveCategory, Site, Rule, LeaveBalance, Employee, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-001-analysis-class.puml) · [robustness](diagrams/uc-001-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `preview(category, dates)` | 2, 2a | the employee is signed in | nothing changes; the balance and each failed rule's explanation are returned | AC-001-02 |
| `submit(category, dates)` | 3, 4, 4a-4c | the employee is signed in | a LeaveRequest is made, Pending, Approved or Refused; if Approved, the balance is reduced; the change is logged; `request.submitted` or `request.decided` is sent | AC-001-01, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08 |

## Design

In the leave hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-001-design-sequence.puml) · [design class diagram](diagrams/uc-001-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `preview`, `submit` | RequestLeaveService | application | controller | the use case's one entry point behind `leave.RequestLeave` |
| sign-in | leave.Identity | port | mechanism: sign-in | decided once in the hexagons page |
| `employee(id)` | leave.Directory | port | indirection | another context's data, through its port |
| keeping | leave.Rules | port | mechanism: keeping | decided once in the hexagons page |
| rule checks | RuleCheck | domain | mechanism: rule checks | decided once in the hexagons page |
| the time | leave.Clock | port | mechanism: the time | decided once in the hexagons page |
| `submit(verdict, needsApproval)` | LeaveRequest | domain | creator | it holds the state the step changes or reads |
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

1. The employee chooses a leave category and the dates.
2. The system shows their balance in that category and whether the rules allow the dates, with the reason for any rule that fails.
3. The employee submits the request.
4. The system checks it against the category's and site's rules and the balance, and records it as Pending.
5. The system e-mails the employee's immediate manager to approve it, and shows the employee that it waits for them.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-001-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [state](diagrams/uc-001-state.puml)

```mermaid
flowchart TD
  S1["1. The employee chooses a leave category an"] --> S2
  S2["2. The system shows their balance in that c"] --> S3
  S3["3. The employee submits the request."] --> S4
  S4["4. The system checks it against the categor"] --> S5
  S5["5. The system e-mails the employee's immedi"]
```

## Extensions

- **2a.** A rule fails: the system names it and the employee may change the dates or category. (RULE-001)
- **4a.** A rule fails on submit: the system records the request as Refused, naming the rule, and e-mails the employee. (RULE-001)
- **4b.** The employee needs no approval: the system records the request as Approved, reduces the balance and e-mails the employee.
- **4c.** The request starts more than 18 months ahead: the system refuses it, saying so. (RULE-002)

### At any step

- **\*a.** The mail server is down: the request is kept, and the e-mail is sent when it is back.

## Postconditions

- On success: the request is Pending, or Approved with the balance reduced; the change is logged.
- On any failure: nothing is recorded.

## Business rules

- RULE-001, RULE-002.

## Acceptance criteria

In [UC-001.feature](UC-001.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
