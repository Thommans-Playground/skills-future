---
id: UC-012
uid: 01a2abe0-33e3-76bc-9c6c-9dec4ed94e23
type: usecase
title: Search the activity log
level: user-goal
actor: HR clerk or system administrator
secondary_actors: [PortalSignOn]
contexts: [audit, staff]
concepts: [ActivityLogEntry, Employee, LeaveRequest]
extends:
needs: [UC-001]
requirement: [REQ-009]
realises: [FR-022, NFR-008, NFR-007, NFR-013]
status: approved
---

# UC-012: Search the activity log

## Goal

An HR clerk or administrator finds who changed what, when, and from what to what, for an employee, a request or a
period, and can trust that no one has altered it.

**Trigger:** a question about a request or balance ("why do I have fewer days?"), an audit, or a suspected mistake.

## Preconditions

- The actor is signed in and is an HR clerk or system administrator.

## Analysis

Diagrams: [analysis class diagram](diagrams/uc-012-analysis-class.puml) · [robustness](diagrams/uc-012-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `searchActivityLog(employee, requestId, from, to, page)` | 1–2 | the actor is an HR clerk or system administrator; at least one filter is given | none: matching ActivityLogEntry records, newest first, 50 a page, each with who, role, when, action, record, before and after | AC-012-01, AC-012-02, AC-012-03, AC-012-04, AC-012-05, AC-012-06 |

## Design

In the [audit hexagon](../../architecture/hexagons.md#audit). Diagrams: [design sequence](diagrams/uc-012-design-sequence.puml) ·
[design class diagram](diagrams/uc-012-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the search | `SearchLogService` | application | controller | it is the use case |
| allow only HR clerks and administrators | `AccessPolicy` | domain | mechanism: who may do what | NFR-007 |
| hide the leave type of sick leave from administrators who are not HR | `ActivityLogEntry.shownTo(role)` | domain | information expert | NFR-013 |
| query without any way to change | `audit.LogEntries` (append and query only) | port | mechanism: keeping | NFR-008 |
| refuse a search with no filter or a range over a year | `LogQuery` | domain | information expert | keeps the answer bounded |
| report a refusal | `Refused(code, message)` | application | mechanism: refusals | |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing: a read |
| What else runs at the same time? | every change in every context appends entries; the search shows what is committed when it reads |
| How consistent is it? | one read |
| What if a part crashes mid-way? | nothing changes |
| What does the actor see while waiting? | the first page at once; the log's size is unknown (OPEN-010, OPEN-012) |
| What does it cost? | indexes on employee, record and time |
| Pattern and decision | none |

## Main success scenario

1. The HR clerk opens "Activity log" and gives an employee, a request, a date range, or several of these.
2. The system shows the matching entries, newest first, 50 to a page: who, in which role, when, the action, the
   record, and the values before and after.
3. The HR clerk pages through them.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-012-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. Give filters"] --> S2["2. Matching entries, newest first"]
  S2 --> S3["3. Page through"]
  S1 -- "1a. no filter" --> E1a["Give an employee, a request or dates."]
  S1 -- "1b. range over a year" --> E1b["At most one year at a time."]
  S2 -- "2a. none match" --> E2a["No entries match."]
```

## Extensions

- **1a.** No filter is given: "Give an employee, a request or dates."
- **1b.** The date range is longer than one year or ends before it starts: "Search at most one year at a time." or
  "The range cannot end before it starts."
- **2a.** No entry matches: "No entries match."
- **2b.** The actor is a system administrator without the HR clerk role: entries about sick leave show "absence"
  instead of the leave type.

### At any step

- **\*a.** The portal session has ended: sent to the portal's sign-in.
- **\*b.** The actor is neither: "You cannot do this."
- **\*c.** Anyone tries to change or delete an entry: the application offers no way to, and the database refuses it.

## Postconditions

- On success and on failure: nothing has changed.

## Business rules

- RULE-008 Every change logged, never altered.
- This use case changes no state, so it has no state diagram.

## Acceptance criteria

In [UC-012.feature](UC-012.feature).

## Open questions

- OPEN-010: how long entries are kept

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting point: nothing exists for UC-012; start from step 1? | yes | assumed, not asked: yes |
| 2026-12-25 | Find by what you set: employee, request, date range? | yes, as FR-022 says | assumed, not asked: yes |
| 2026-12-25 | Should system administrators see sick leave as sick leave in the log? | no, as "absence" (NFR-013) | assumed, not asked: no |
| 2026-12-25 | Export the log? | no: not asked for | assumed, not asked: no, left out |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-012 first? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve UC-012? | yes | not asked: left draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
