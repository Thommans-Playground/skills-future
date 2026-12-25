---
id: UC-009
uid: 01a2abe0-33de-7556-bf74-788c3bab3a82
type: usecase
title: Take in employee changes from HR
level: system-step
actor: none
secondary_actors: [HrLegacySystem, CompanyEmail]
contexts: [staff, leave, audit]
concepts: [Employee, EmployeeChanged, Site, HrLegacySystem, LeaveBalance, LeaveRequest, ActivityLogEntry, LeaveRequestStatusChanged]
extends:
needs: []
requirement: [REQ-011, REQ-015]
realises: [FR-023, FR-024, FR-004, FR-021, NFR-004, NFR-010]
status: approved
---

# UC-009: Take in employee changes from HR

## Goal

The application knows every employee HR knows, with their site and approving manager, by 07:00 the next working
day, without anyone typing it in; a record it cannot use changes nothing and reaches the system administrator.

**Trigger:** the nightly timer at 02:00 (no use case comes before it, so `extends:` is empty).

## Preconditions

- HR's legacy systems can be read (how is OPEN-013, and what they hold is OPEN-003).

## Analysis

Diagrams: [analysis class diagram](diagrams/uc-009-analysis-class.puml) · [robustness](diagrams/uc-009-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `importEmployeeChanges(runDate)` | 1–3 | no run for `runDate` has finished | for each usable record: an Employee is made `Active`, changed, or set `Left`, an ActivityLogEntry is added and an EmployeeChanged is recorded in staff's outbox; each record that cannot be used leaves its employee unchanged and is kept in the run log; the run is recorded with its counts | AC-009-01, AC-009-02, AC-009-03, AC-009-04, AC-009-05, AC-009-06, AC-009-07, AC-009-10 |
| `onEmployeeChanged(event)` | 4 | the event has not been handled before | joined: a LeaveBalance for each leave type this year; approving manager changed: each `Pending` request of the employee has the new approver and a LeaveRequestStatusChanged; left: each `Pending` request is `Withdrawn` | AC-009-08, AC-009-09, AC-009-11 |

## Design

In the [staff hexagon](../../architecture/hexagons.md#staff), with the leave hexagon reacting to `employee.changed`.
Diagrams: [design sequence](diagrams/uc-009-design-sequence.puml) · [design class diagram](diagrams/uc-009-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the nightly run | `ImportEmployeeChangesService` | application | controller | it is the use case |
| start it at 02:00 each night | the `scheduler` adapter | adapter | mechanism: timers | |
| read the changes and translate legacy fields | the `hr-feed` adapter behind `staff.HrFeed` | port | mechanism: keeping | anti-corruption layer: legacy names stop at the edge |
| refuse a record naming an unknown site or manager | `Employee.join(...)`, `Employee.change(...)` | domain | information expert | the employee guards its own data |
| keep each employee and its event together | `staff.Employees` with the outbox | port | mechanism: sending | the event is never lost |
| run the same night twice without doubling | the run log keyed by `runDate` and the record's key | port | mechanism: two edits at once | a restart after a crash |
| alert the system administrator | `staff.Alerts` | port | mechanism: refusals | NFR-010 |
| log each change | `audit.ActivityLog` | port | mechanism: history | |
| react in leave | `EmployeeChangedHandler` behind `leave.OnEmployeeChanged` | application | controller | staff does not call leave |
| handle each event once | the handler records the event ID | port | mechanism: sending | Idempotent Consumer |
| move Pending requests to the new approver | `LeaveRequest.reassign(approver)` | domain | information expert | RULE-004 |
| know this year | `leave.Clock` | port | mechanism: the time | |
| give the new employee its ID | `Employee` | domain | mechanism: ids | the HR number is kept as an attribute |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | each employee's record, for its own save; the run holds no lock across records |
| What else runs at the same time? | employees and managers working at night (rare at 02:00, possible across time zones): a submit by an employee whose approver changes this night takes the per-employee lock, so the handler moves the request after it is saved; a manager deciding a request at the moment it is moved to a new approver: the version makes one of them look again (UC-002 2a); HR adjusting a balance (UC-008); rule activation at 00:05 (UC-007), done before 02:00 |
| How consistent is it? | one transaction per employee in staff; leave catches up from the outbox within a minute |
| What if a part crashes mid-way? | a run restarted for the same date skips records already taken in; the outbox is re-sent and the handler ignores events it has handled |
| What does the actor see while waiting? | no one waits; the run must finish by 07:00 (NFR-004) |
| What does it cost? | one run a night; the number of records is OPEN-012 |
| Pattern and decision | Anti-Corruption Layer, Transactional Outbox and Idempotent Consumer, because the legacy format must not leak in and leave must not miss a change; ADR waits on OPEN-013 |

## Main success scenario

1. At 02:00 the system reads from HR's legacy systems the changes since its last finished run.
2. For each record, the system translates it and finds the site and approving manager it names.
3. The system takes it in: a joiner becomes an `Active` employee, a change of site or approving manager is saved, a
   leaver is set `Left`; each is logged and published as `employee.changed`.
4. The leave context reacts: a joiner gets a balance of each leave type for this year; when an approving manager
   changes, the employee's waiting requests move to the new approver, who is e-mailed a link to each; a leaver's
   waiting requests are withdrawn.
5. The system records the run as finished, with the counts taken in and refused.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-009-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[Employee lifecycle](../../ontology/staff/diagrams/employee-states.puml) ·
[this use case's state view](diagrams/uc-009-state.puml)

```mermaid
flowchart TD
  S1["1. 02:00: read changes"] --> S2["2. Translate; find site and manager"]
  S2 --> S3["3. Join, change or leave; log; publish"]
  S3 --> S4["4. Leave reacts"]
  S4 --> S5["5. Run finished"]
  S1 -- "1a. HR systems do not answer" --> E1a["Retry; alert"]
  S2 -- "2a. record unusable" --> E2a["Employee unchanged; alert"]
  S5 -- "5a. not done by 07:00" --> E5a["Alert"]
```

## Extensions

- **1a.** HR's legacy systems do not answer: the system tries again every 15 minutes until 06:00, then alerts the
  system administrator; employees stay as they were.
- **2a.** A record cannot be read, or names a site or approving manager the system does not know: that employee is
  left unchanged, the record is kept in the run log with the reason, and the system administrator is alerted within
  15 minutes; the other records are taken in.
- **2b.** A record names the employee as their own approving manager: treated as 2a.
- **3a.** A change for an employee who is `Left`: treated as 2a.
- **4a.** The new approving manager is the employee themselves or unknown to leave: cannot happen after 2a and 2b.
- **5a.** The run has not finished by 07:00: the system administrator is alerted.

### At any step

- **\*a.** The run is started again for the same night (after a crash): records already taken in are skipped.
- **\*b.** The same `employee.changed` reaches leave twice: the second has no effect.

## Postconditions

- On success: every usable record is in staff, logged and published; leave has balances for joiners and waiting
  requests with the right approver; the run is recorded.
- On any failure: each unusable record's employee is unchanged and the administrator has been alerted.

## Business rules

- RULE-004 Only the approver decides (the approver moves with the employee); RULE-008 Every change logged.

## Acceptance criteria

In [UC-009.feature](UC-009.feature).

## Open questions

- OPEN-003: whether HR's systems are keyed well enough for the feed, and which data is legacy
- OPEN-013: how the legacy systems are read
- OPEN-014: what happens to a leaver's approved leave after their last day
- OPEN-012: how many records a night

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting point: nothing exists for UC-009; start from step 1? | yes | assumed, not asked: yes |
| 2026-12-25 | When does the nightly run start? | 02:00, to finish well before 07:00 | assumed, not asked: 02:00 |
| 2026-12-25 | When an approving manager changes, do waiting requests move? | yes, to the new approver, who is e-mailed | assumed, not asked: yes |
| 2026-12-25 | What happens to a leaver's waiting requests? | withdrawn by the system | assumed, not asked: withdrawn |
| 2026-12-25 | A joiner's first-year entitlement: whole or pro rata? | the yearly entitlement rule decides; pro rata is a rule value HR sets | assumed, not asked: the rule decides |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-009 first? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve UC-009? | yes | not asked: left draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
