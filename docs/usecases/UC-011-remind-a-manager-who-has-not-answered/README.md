---
id: UC-011
uid: 01a2ab13-3fe7-7009-b497-79eb240acfa8
type: usecase
title: Remind a manager who has not answered
level: user-goal
actor: Timer
secondary_actors: []
contexts: [leave]
concepts: [LeaveRequest]
extends:
needs: [UC-001]
requirement: [REQ-014]
realises: [FR-018]
status: approved
---

# UC-011: Remind a manager who has not answered

## Goal

A request does not wait for ever on a manager.

**Trigger:** the timer runs.

## Preconditions

- The waiting time is set (OPEN-006).

## Analysis

LeaveRequest, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-011-analysis-class.puml) · [robustness](diagrams/uc-011-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `run()` | 1, 2, 2a | none | each request waiting longer than the set time sends `request.waiting`; approved leave past its first day is Taken | AC-011-01, AC-011-02, AC-011-03 |

## Design

In the leave hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-011-design-sequence.puml) · [design class diagram](diagrams/uc-011-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `run` | RunTimersService | application | controller | the use case's one entry point behind `leave.RunTimers` |
| the time | leave.Clock | port | mechanism: the time | decided once in the hexagons page |
| keeping | leave.Requests | port | mechanism: keeping | decided once in the hexagons page |
| `remindIfWaiting(now)` | LeaveRequest | domain | information expert | it holds the state the step changes or reads |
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

1. The timer runs.
2. The system finds pending requests that have waited longer than the set time, and e-mails each manager a reminder.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-011-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [state](diagrams/uc-011-state.puml)

```mermaid
flowchart TD
  S1["1. The timer runs."] --> S2
  S2["2. The system finds pending requests that h"]
```

## Extensions

- **2a.** Approved leave whose first day has passed: the system records it as Taken.

## Postconditions

- Each long-waiting request's manager is reminded once per waiting time.

## Business rules

- none.

## Acceptance criteria

In [UC-011.feature](UC-011.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
