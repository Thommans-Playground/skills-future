---
id: UC-005
uid: 01a2ab13-3fe3-77a3-afc5-bb2e2fb371e6
type: usecase
title: Override a refusal
level: user-goal
actor: HR clerk
secondary_actors: []
contexts: [leave]
concepts: [LeaveRequest, Override, LeaveBalance]
extends:
needs: [UC-001]
requirement: [REQ-007, REQ-006]
realises: [FR-011, FR-010, NFR-005]
status: approved
---

# UC-005: Override a refusal

## Goal

An HR clerk sets aside a rule that wrongly refused a request, with the reason on record.

**Trigger:** an employee asks HR about a refusal.

## Preconditions

- A request is Refused by a rule (UC-001).

## Analysis

LeaveRequest, Override, LeaveBalance, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-005-analysis-class.puml) · [robustness](diagrams/uc-005-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `override(requestId, reason)` | 1-4, 2a, 3a, 3b | the person is an HR clerk | an Override is added to the request, which becomes Pending or Approved (balance reduced); logged; `request.submitted` or `request.decided` sent | AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06 |

## Design

In the leave hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-005-design-sequence.puml) · [design class diagram](diagrams/uc-005-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `override` | OverrideRefusalService | application | controller | the use case's one entry point behind `leave.OverrideRefusal` |
| sign-in | leave.Identity | port | mechanism: sign-in | decided once in the hexagons page |
| keeping | leave.Requests | port | mechanism: keeping | decided once in the hexagons page |
| `employee(id)` | leave.Directory | port | indirection | another context's data, through its port |
| `override(by, reason, needsApproval)` | LeaveRequest | domain | information expert | it holds the state the step changes or reads |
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

1. The clerk opens the refused request.
2. The system shows the rule that refused it.
3. The clerk overrides it, giving a reason.
4. The system records the override, sets the request to Pending and e-mails the manager, or to Approved if no approval is needed, and logs it.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-005-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [state](diagrams/uc-005-state.puml)

```mermaid
flowchart TD
  S1["1. The clerk opens the refused request."] --> S2
  S2["2. The system shows the rule that refused i"] --> S3
  S3["3. The clerk overrides it, giving a reason."] --> S4
  S4["4. The system records the override, sets th"]
```

## Extensions

- **3a.** No reason is given: the system asks for one and changes nothing. (RULE-006)
- **3b.** The person is not an HR clerk: the system refuses (OPEN-005). (RULE-006)
- **2a.** The manager refused it, not a rule: the system says only rule refusals can be overridden.

## Postconditions

- On success: the request carries the override and moves on; the log shows who, why and when.
- On any failure: the request stays Refused.

## Business rules

- RULE-006.

## Acceptance criteria

In [UC-005.feature](UC-005.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
