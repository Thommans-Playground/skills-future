---
id: UC-001
uid: 01a2abd6-c492-734a-b9d6-8c44a945f416
type: usecase
title: Request leave
level: user-goal
actor: Employee
secondary_actors: [PortalSignOn, CompanyEmail]
contexts: [leave, leave-policy, staff, audit]
concepts: [LeaveRequest, LeavePeriod, LeaveType, LeaveBalance, RulesCheck, RuleBreach, LeavePolicy, LeaveRule, Employee, ActivityLogEntry, LeaveRequestStatusChanged]
extends:
needs: [UC-009]
requirement: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-012]
realises: [FR-001, FR-002, FR-003, FR-004, FR-005, FR-008, FR-013, FR-014, FR-021, NFR-001, NFR-002, NFR-003]
status: approved
---

# UC-001: Request leave

## Goal

The employee has asked for leave and knows at once whether the rules accept it, and if so, who decides it or that it
is already approved.

**Trigger:** the employee wants time off and opens "Ask for leave" in the portal.

## Preconditions

- The employee is signed in through the portal (NFR-006) and is `Active` in staff (UC-009 took them in).
- A company LeavePolicy holds at least the yearly entitlement rule for each leave type.

## Analysis

The words this use case needs and how they relate, then what the employee touches, what coordinates the flow and what
is kept. Diagrams: [analysis class diagram](diagrams/uc-001-analysis-class.puml) ·
[robustness](diagrams/uc-001-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `showRequestForm()` | 1 | the employee is signed in | none: the leave types and the employee's balance of each are returned | AC-001-14 |
| `submitLeaveRequest(leaveType, period, submitKey)` | 2 | the employee is `Active` | a LeaveRequest is made with its days worked out for the site; if the rules accept and approval is needed it is `Pending` with `approver` and `pendingSince` set; if no approval is needed it is `Approved`; if the rules refuse it is `RuleRefused` with its RuleBreach copies; an ActivityLogEntry is added; a LeaveRequestStatusChanged is recorded in the outbox unless `RuleRefused` | AC-001-01, AC-001-03, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-11, AC-001-15, AC-001-16 |

## Design

The classes that do the work, each in the core, a port or an adapter of the [leave hexagon](../../architecture/hexagons.md#leave).
Diagrams: [design sequence](diagrams/uc-001-design-sequence.puml) · [design class diagram](diagrams/uc-001-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `submitLeaveRequest` | `RequestLeaveService` | application | controller | it is the use case |
| know who is asking | `staff.SignedInUser` | port | mechanism: sign-in | decided once for every page |
| check the employee may ask for their own leave | `AccessPolicy` | domain | mechanism: who may do what | decided once |
| find the employee's site, approver and mark | `leave.StaffDirectory` | port | indirection | staff owns employees |
| work out the working days of the period | `LeavePeriod` | domain | information expert | it holds the dates; the site's working days come with the policy |
| judge the request against the rules in force | `leave.RulesCheck`, answered by `RulesCheck` in leave-policy | port | indirection | leave-policy owns the rules (RULE-009) |
| make the request and set its status from the verdict and the mark | `LeaveRequest.submit(verdict, needsApproval, approver)` | domain | creator | the request holds its own status and guards RULE-003 and RULE-004 |
| keep the request | `leave.LeaveRequests` | port | mechanism: keeping | one transaction per aggregate |
| stop two submits of one employee spending the same days | `leave.LeaveRequests.lockEmployee(employee)` | port | mechanism: two edits at once | the check and the save happen under one lock |
| refuse a double submit | `submit_key` guard in the `db` adapter | port | mechanism: two edits at once | a retry finds the first request |
| log the submit | `audit.ActivityLog` | port | mechanism: history | every change, same transaction |
| tell the manager or the employee | outbox, then `leave.Mailer` | port | mechanism: sending | after the commit, once per event |
| say why a submit is refused, or that it failed validation | `Refused(code, message)` | application | mechanism: refusals | one shape for every refusal |
| give the request its ID | `LeaveRequest` | domain | mechanism: ids | the ID exists before the save |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | a per-employee lock while the rules check and the save run, under 2 seconds (NFR-002) |
| What else runs at the same time? | another submit, a cancel or an override for the same employee (held off by the per-employee lock, so RULE-001 and RULE-002 see every Pending request); an HR adjustment (UC-008) or an award (UC-006) on the employee's balance (a balance read a moment earlier only matters if it took days away, which an HR adjustment may: the check then saw the old balance, and HR can correct it); the nightly HR feed (UC-009) changing the employee's approving manager (a request saved before the change is moved by UC-009's step 4); rule activation at 00:05 (UC-007 *a: the check reads the rules in force on the submit date, RULE-009) |
| How consistent is it? | one transaction: the request, its log entry and its outbox row |
| What if a part crashes mid-way? | nothing is half saved; the page shows "Something went wrong. Try again." and a retry with the same `submitKey` gives the first result |
| What does the actor see while waiting? | the result within 2 seconds (NFR-002) |
| What does it cost? | one lock per employee per submit; one outbox row |
| Pattern and decision | Transactional Outbox, because an e-mail must not be lost after the save (the sending mechanism); no ADR yet |

## Main success scenario

1. The employee opens "Ask for leave". The system shows the leave types and how many days of each they have left.
2. The employee chooses a leave type, a first and last day, and whether either is a half day, and submits.
3. The system works out the working days of the period for the employee's site and checks the request against the
   rules in force today for that site and leave type.
4. The rules accept it, and the employee needs approval: the system records the request as `Pending` with their
   approving manager as approver, logs it, and e-mails the manager a link to decide it.
5. The system shows the request: "Sent to <manager> for approval", with its days and the balance left after it.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-001-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[LeaveRequest lifecycle](../../ontology/leave/diagrams/leave-request-states.puml) ·
[this use case's state view](diagrams/uc-001-state.puml)

```mermaid
flowchart TD
  S1["1. Open Ask for leave"] --> S2["2. Choose type and days, submit"]
  S2 --> S3["3. Work out days, check the rules"]
  S3 --> S4["4. Pending with the manager, logged, manager e-mailed"]
  S4 --> S5["5. Sent for approval"]
  S2 -- "2a. a field is wrong" --> E2a["Message beside the field; nothing saved"]
  S3 -- "3a. the rules refuse" --> E3a["RuleRefused; each broken rule shown"]
  S4 -- "4a. no approval needed" --> E4a["Approved; employee e-mailed"]
  S4 -- "4b. no approving manager on record" --> E4b["Not saved; ask HR"]
```

## Extensions

- **2a.** A field is missing or wrong (no leave type, the last day before the first, a half day on a one-day request
  that is not a half day): the system shows a message beside each field; nothing is saved.
- **3a.** The rules refuse it (not enough balance, an overlap with another request, a day beyond eighteen months
  ahead or before the previous calendar year, too little notice, a closed period, too many days in one request): the
  system records it as `RuleRefused` with each RuleBreach, logs it, shows each broken rule in plain words, and says
  HR can be asked to override it. No manager is e-mailed.
- **4a.** The employee needs no approval: the system records it as `Approved`, logs it, e-mails the employee, and
  shows "Approved".
- **4b.** No approving manager is on record for the employee: the system saves nothing and shows "We cannot find
  your approving manager. Please contact HR." (OPEN-001)

### At any step

- **\*a.** The portal session has ended: the person is sent to the portal's sign-in; nothing is saved.
- **\*b.** The employee submits twice (a double click, or a retry after a time-out): the second submit has no
  further effect and shows the first result.
- **\*c.** The company e-mail service does not answer: the request is saved as above; the e-mail waits and is sent
  when the service is back; after 1 hour the system administrator is alerted (NFR-010).
- **\*d.** Two submits by the same employee arrive together and only one fits the balance: the first is checked and
  saved, the second is checked after it and refused by RULE-001.

## Postconditions

- On success: a LeaveRequest exists as `Pending` (with approver), `Approved` or `RuleRefused`, with one activity log
  entry; for `Pending` and `Approved`, one e-mail is on its way.
- On any failure: no request and no log entry are saved.

## Business rules

- RULE-001 Enough balance; RULE-002 No overlap; RULE-003 Request window; RULE-004 Only the approver decides (sets the
  approver); RULE-008 Every change logged; RULE-009 Rules in force on the day of submission.
- The site's LeaveRules: yearly entitlement, lowest balance, notice, most days in one request, closed period.

## Acceptance criteria

In [UC-001.feature](UC-001.feature).

## Open questions

- OPEN-001: which manager approves when an employee has several
- OPEN-005: is sick leave asked for ahead, recorded after, or both
- OPEN-012: how many users, for NFR-002's load test

## Asked

Nobody could be asked; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Starting point: nothing exists for UC-001; start from step 1? | yes | assumed, not asked: yes |
| 2026-12-25 | Show the balance on the request form? | yes, each leave type's days left | assumed, not asked: yes |
| 2026-12-25 | Keep a request the rules refused? | yes, as RuleRefused, for a possible override | assumed, not asked: yes |
| 2026-12-25 | No approving manager on record: what happens? | save nothing; tell the employee to contact HR | assumed, not asked: save nothing |
| 2026-12-25 | Examples under REQ-001, REQ-002: adopt half days, past sick days, balance, overlap, closed period, notice? | adopt all but past sick days, which waits for OPEN-005 | assumed, not asked: adopt; past sick days later |
| 2026-12-25 | Find by what you set: can the employee list requests by leave type and status? | yes, in UC-004 | assumed, not asked: yes, AC-004-03 |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-001 first? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve UC-001? | yes | not asked: left draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
