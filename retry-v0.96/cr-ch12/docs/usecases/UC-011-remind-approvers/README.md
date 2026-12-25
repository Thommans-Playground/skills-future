---
id: UC-011
uid: 01a2abe0-33e2-7f66-99cc-a8e3edfd7dfc
type: usecase
title: Remind approvers
level: system-step
actor: none
secondary_actors: [CompanyEmail]
contexts: [leave, staff]
concepts: [LeaveRequest, Employee, CompanyEmail]
extends: UC-001
needs: [UC-001, UC-002]
requirement: [REQ-014]
realises: [FR-015]
status: approved
---

# UC-011: Remind approvers

## Goal

A request does not sit unanswered: a manager who has not decided a request within two working days is reminded by
e-mail, once each working day, until they decide or it is taken back.

**Trigger:** the daily timer at 08:00 on each working day, after UC-001 put requests before managers.

## Preconditions

- Requests are `Pending` (UC-001 step 4, UC-005 step 4, or UC-009 step 4).

## Analysis

Diagrams: [analysis class diagram](diagrams/uc-011-analysis-class.puml) · [robustness](diagrams/uc-011-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `remindApprovers(today)` | 1–3 | today is a working day | for each approver with requests `Pending` for two working days or more and not reminded today: one reminder e-mail is in the outbox listing those requests; each request's `lastRemindedOn` is today | AC-011-01, AC-011-02, AC-011-03, AC-011-04, AC-011-05 |

## Design

In the [leave hexagon](../../architecture/hexagons.md#leave). Diagrams: [design sequence](diagrams/uc-011-design-sequence.puml) ·
[design class diagram](diagrams/uc-011-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the daily run | `RemindApproversService` | application | controller | it is the use case |
| start it at 08:00 on working days | the `scheduler` adapter | adapter | mechanism: timers | |
| decide whether a request is due a reminder | `LeaveRequest.dueReminder(today, calendar)` | domain | information expert | it holds `pendingSince` and `lastRemindedOn` |
| count working days | `leave.Clock` and the site calendar | port | mechanism: the time | testable with a fixed clock |
| send one e-mail per approver, once a day | outbox, then `leave.Mailer` | port | mechanism: sending | the outbox key is approver and day |
| keep `lastRemindedOn` | `leave.LeaveRequests` | port | mechanism: keeping | |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | each request's version, for its own save |
| What else runs at the same time? | a manager deciding (UC-002) or an employee withdrawing (UC-003) a request at 08:00: the run reads only committed `Pending` requests and its save of `lastRemindedOn` fails on a changed version, so that request is left out of the e-mail; the HR feed has finished by 07:00 (UC-009) |
| How consistent is it? | per approver: the e-mail and the `lastRemindedOn` of its requests in one transaction |
| What if a part crashes mid-way? | run again the same day, it skips requests reminded today |
| What does the actor see while waiting? | no one waits |
| What does it cost? | one e-mail per approver a day at most |
| Pattern and decision | none |

## Main success scenario

1. At 08:00 on a working day, the system finds the `Pending` requests that have waited two working days or more and
   were not reminded today.
2. For each approver, the system sends one e-mail listing those requests, each with a link to decide it.
3. The system notes on each request that it was reminded today.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-011-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. 08:00: find requests due"] --> S2["2. One e-mail per approver"]
  S2 --> S3["3. Note reminded today"]
  S1 -- "1a. none due" --> E1a["Nothing sent"]
  S1 -- "1b. not a working day" --> E1b["Does not run"]
```

## Extensions

- **1a.** No request is due: nothing is sent.
- **1b.** Today is not a working day: the run does nothing.
- **2a.** The e-mail service does not answer: the e-mail waits in the outbox (as UC-001 \*c).
- **3a.** A request was decided or withdrawn between steps 1 and 3: it is left out.

### At any step

- **\*a.** The run is started twice on one day: the second sends nothing.

## Postconditions

- Each approver with due requests has one reminder on its way; nothing else changes.

## Business rules

- RULE-004: the reminder goes to the request's approver only.
- No lifecycle state changes (only `lastRemindedOn`), so this use case has no state diagram.

## Acceptance criteria

In [UC-011.feature](UC-011.feature).

## Open questions

- OPEN-006: what happens when a manager does not answer at all (escalation is not in this use case)
- OPEN-008: delegation for an absent manager

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting point: nothing exists for UC-011; start from step 1? | yes | assumed, not asked: yes |
| 2026-12-25 | One e-mail per approver, or one per request? | one per approver, listing the requests | assumed, not asked: one per approver |
| 2026-12-25 | What time? | 08:00 local, on working days | assumed, not asked: 08:00 |
| 2026-12-25 | Escalate after several reminders? | no: left to OPEN-006 | assumed, not asked: no, left out |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-011 first? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve UC-011? | yes | not asked: left draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
