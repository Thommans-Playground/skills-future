# Plan: UC-001 Request leave

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-001-request-leave` (lower case), made once the plan is approved.
**Proves:** AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-12, AC-001-13, AC-001-14, AC-001-15, AC-001-16 (from [UC-001.feature](UC-001.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The log at the bottom is kept as
you go, with the same step IDs.

## What we are building, and why

An employee asks for leave and learns at once whether the rules accept it, and who decides it. It helps every employee and removes HR's manual policy check ([use case](README.md); REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-012).

**This is the first plan, chosen for the biggest risk.** The riskiest part of the product is the core's main abstraction: a rules check that HR can change without a release (H1 in the [product plan](../../product/plan.md)) and that two submits cannot get round. So this plan is a thin slice through every layer with one input of each kind: one leave type (vacation), one LeaveRule kind (yearly entitlement, read as the balance) plus RULE-002 and RULE-003, one approver, one e-mail. It runs ahead of the order in the dependency graph, where UC-007 and UC-009 come first: their data is seeded by test fixtures behind `policy.LeavePolicies` and `staff.FindEmployee` until their own plans are built. What it leaves for later: the other rule kinds (notice, closed period, most days, award limit) in UC-007's plan, the HR feed in UC-009's, and every real adapter.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-012. Today they are draft; this plan waits for their approval and for
  UC-001's.
- The use cases it needs are done, from its `needs:` line: UC-009, which this first plan replaces with a fixture of employees (see above).
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **none is chosen.** Every adapter on the
  [hexagons page](../../architecture/hexagons.md) waits for OPEN-013 (what the existing hardware and middleware
  offer), so this plan stops before the real adapters: `web`, `db` (with the outbox table), `email`, `portal-sso`. `/vbench:adr` is offered for each; each gets
  its own plan step (integration level, the same contract suite) once decided.
- No service exists yet. The single deployable `vacation-tracking` (four modules) is scaffolded with its stack's skill
  before the first plan's S-01, once the stack is chosen (OPEN-013). This slice needs from the scaffold only the module
  layout, the test folders and the linter; a broker, metrics and an image are left out until a real adapter needs them.

## What this plan removed

- No rules engine or rule language: a fixed list of LeaveRule kinds, each a small class (the ontology's choice), so nothing is bought or built for rule parsing.
- No separate balance store to update on submit: days used are counted from `Pending` and `Approved` requests, so the submit saves one aggregate.
- The e-mail templates are plain text for the pilot; HTML mail is left out until someone asks.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | LeavePeriod: working days, half days | leave · core | unit | AC-001-08 | planned |
| S-02 | LeaveRequest.submit: status from verdict, mark, approver | leave · core | unit | AC-001-01, AC-001-03, AC-001-06, AC-001-09 | planned |
| S-03 | RulesCheck with three rules and its plain words | leave-policy · core | unit | AC-001-05 | planned |
| S-04 | leave.RulesCheck, leave.StaffDirectory, leave.LeaveRequests, leave.LeaveBalances, audit.ActivityLog with fakes | leave · `leave.RulesCheck`, `leave.StaffDirectory`, `leave.LeaveRequests`, `leave.LeaveBalances`; audit · `audit.ActivityLog` | contract | AC-001-11, AC-001-15 | planned |
| S-05 | leave.Mailer and the outbox dispatcher, with a fake | leave · `leave.Mailer` | contract | AC-001-02, AC-001-04, AC-001-12 | planned |
| S-06 | RequestLeaveService behind leave.RequestLeave | leave · core, `leave.RequestLeave` | unit | AC-001-07, AC-001-16 | planned |
| S-07 | in-memory wiring and the acceptance suite | leave · composition | acceptance | AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-12, AC-001-13, AC-001-14, AC-001-15, AC-001-16 | planned |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, `composition` for the wiring.

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

Domain first, then the ports the use case calls, then the use case, then the wiring; the outbox dispatcher comes after the e-mail port it calls.

```mermaid
flowchart TD
  S01["S-01 LeavePeriod"] --> S02["S-02 LeaveRequest.submit"]
  S02["S-02 LeaveRequest.submit"] --> S03["S-03 RulesCheck"]
  S03["S-03 RulesCheck"] --> S04["S-04 driven ports"]
  S04["S-04 driven ports"] --> S05["S-05 outbox"]
  S05["S-05 outbox"] --> S06["S-06 use case"]
  S06["S-06 use case"] --> S07["S-07 wiring"]
```

## Patterns we use

### Transactional Outbox

**Pattern:** Transactional Outbox
**Problem:** the e-mail must follow the saved status change, never be lost if the e-mail service is down, and never
go out for a change that was rolled back.
**Candidates:** plain code first: send the e-mail after the save; lost when the process stops between the two. A
two-phase commit: not offered by an e-mail service.
**Chosen:** Transactional Outbox, because the event row is saved in the same transaction as the request.
**Look out for:** the dispatcher must send each event once (Idempotent Consumer on the event ID); an outbox that grows
means the e-mail service is down, which the alert of NFR-010 catches.

```mermaid
flowchart LR
  Service --> Tx["one transaction: request + log + outbox row"]
  Tx --> Dispatcher
  Dispatcher --> Mailer["leave.Mailer"]
```

### Specification

**Pattern:** Specification
**Problem:** each LeaveRule kind is a condition a request either meets or breaks, with its own words, and HR changes
their values.
**Candidates:** plain code first: one method with an `if` per rule; every new value would need a release. A general
rule language: HR would need to program.
**Chosen:** Specification, one class per rule kind behind one `breaches(request)` call, because values change and
kinds rarely do.
**Look out for:** a kind that needs data the request does not carry (the employee's other requests for RULE-002):
pass it in, never let the rule read a port.


## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, comments that restate a rule's code instead of naming the RULE- or LeaveRule kind
it enforces and why it sits where it does; they go stale when HR's rule values change.
**Where it applies:** S-01, S-02, S-03, S-06
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (as recorded in VBench's practices library; not reopened in this run, which had no web access). Quote: "Why certain design or implementation decisions were adopted, especially in cases where the decision may seem counter-intuitive."
**Trade-off:** a little more writing for each decision that needs a reason.

### One convention, enforced by tools

**Practice:** the project's style and naming rules are checked by a formatter and linter before each commit.
**Bad practice it prevents:** style drift across four modules written in many small slices.
**Where it applies:** every step, before its commit.
**Source:** Software Sustainability Institute, "Writing readable source code", sections "Be consistent" and "Coding conventions", https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (as recorded in VBench's practices library). Quote: "The golden rule is to be consistent."
**Trade-off:** the tool's rules apply even where we would have chosen otherwise; the language and tools wait for the
stack decision (OPEN-013).

## The steps

### S-01 LeavePeriod and working days

**Why:** Every rule counts days, so the day count must be right before anything else.

**Where it sits:** leave · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `LeavePeriod(firstDay, lastDay, halves)` and `workingDays(calendar)` in the leave module's domain.
2. Test the three rows of AC-001-08 with a Monday-to-Friday calendar, then a period ending before it starts (refused at construction).

**Test level:** unit: the core calls nothing, so a plain unit test with a fixed clock proves it fast

**Check it:** AC-001-08. Run the unit tests of `LeavePeriod`.

**You should see:** 0.5, 1.5 and 2 days for the three examples; the reversed period refused.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-001): count working and half days of a leave period

Every rule and the balance depend on the day count.

Refs: UC-001, AC-001-08
```

**Next:** S-02, LeaveRequest.submit and its rules.
### S-02 LeaveRequest.submit and its rules

**Why:** The request decides its own status (creator, information expert), so its states are proved before any port exists.

**Where it sits:** leave · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `LeaveRequest.submit(verdict, needsApproval, approver)` with the states of the [LeaveRequest lifecycle](../../ontology/leave/leave-request.md).
2. Test: accepted and needs approval gives `Pending` with the approver; no approval gives `Approved`; breaches give `RuleRefused` and keep them; needs approval with no approver is refused with `leave-request.no-approver`.
3. Record a `LeaveRequestStatusChanged` for `Pending` and `Approved`, none for `RuleRefused`.

**Test level:** unit: the core calls nothing, so a plain unit test with a fixed clock proves it fast

**Check it:** AC-001-01, AC-001-03, AC-001-06, AC-001-09. Run the `LeaveRequest` unit tests.

**You should see:** four tests pass, one per move or refusal.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-001): decide a new leave request's status from the rules and the approval mark

The request guards its own status (RULE-004 sets the approver).

Refs: UC-001, AC-001-01, AC-001-03, AC-001-06, AC-001-09
```

**Next:** S-03, The rules check: balance, overlap, window.
### S-03 The rules check: balance, overlap, window

**Why:** The rules check is the biggest risk; it is built in its own hexagon and called only through a port.

**Where it sits:** leave-policy · core (domain service `RulesCheck`). It reaches another hexagon only through a declared port.

**What we do:**

1. Write `RulesCheck.check(request, site, day)` returning RuleBreach values, with the yearly entitlement read from a LeavePolicy and RULE-001, RULE-002 and RULE-003.
2. Test the first four rows of AC-001-05's outline (balance, overlap, eighteen months, before last year), with the exact words.
3. Leave notice, closed period and most days in one request as rows marked for UC-007's plan.

**Test level:** unit: the core calls nothing, so a plain unit test with a fixed clock proves it fast

**Check it:** AC-001-05. Run the `RulesCheck` unit tests.

**You should see:** each breach carries the rule's plain words, as in the feature.

**If it does not work:** compare the expected words character by character; a rule that reads a port is a design error, not a test error.

**Commit:**

```text
feat(UC-001): check a request against balance, overlap and the request window

The rules are leave-policy's, checked as of the submit day (RULE-009).

Refs: UC-001, AC-001-05
```

**Next:** S-04, The ports the use case calls, with fakes.
### S-04 The ports the use case calls, with fakes

**Why:** The use case calls these ports, so they exist before it.

**Where it sits:** leave · ports `leave.RulesCheck` (call), `leave.StaffDirectory` (call), `leave.LeaveRequests` (call), `leave.LeaveBalances` (call); audit · port `audit.ActivityLog` (call), declared in audit. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare each port in its hexagon's `ports/` with the operations of the [design class diagram](diagrams/uc-001-design-class.puml).
2. Write an in-memory fake of each, and one contract suite per port.
3. In the `leave.LeaveRequests` suite: `findBySubmitKey` finds a request saved with that key (AC-001-11); `lockEmployee` makes a second caller wait until the first transaction ends (AC-001-15).
4. Write `policy-call` and `staff-call` as in-process adapters over `policy.CheckRequest` and a fixture behind `staff.FindEmployee`.

**Test level:** contract: one suite written against the port and run here against its fake; the real adapter will run the same suite later

**Check it:** AC-001-11, AC-001-15. Run the contract suites against the fakes.

**You should see:** every suite green on its fake; the lock test shows the second caller after the first.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-001): declare the ports request leave needs, with fakes and contract suites

The use case must call nothing that does not exist yet.

Refs: UC-001, AC-001-11, AC-001-15
```

**Next:** S-05, The e-mail port and the outbox.
### S-05 The e-mail port and the outbox

**Why:** E-mail must follow the commit and survive a down service; the outbox is decided before the use case writes to it.

**Where it sits:** leave · port `leave.Mailer` (call); the outbox table belongs to the `db` adapter, faked in memory. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `leave.Mailer.send(email)` and its contract suite; write a fake that can be told to fail.
2. Write the dispatcher: it reads unsent outbox rows, sends each once by event ID, marks it sent; on failure it keeps it and, after 1 hour, raises an alert through a fake alert channel (the hexagons page gives leave no alert port yet: a `leave.Alerts` port, or the staff alert channel, is decided with the adapter ADR).
3. Write the two e-mail texts: manager's link to decide, employee's approval.

**Test level:** contract: one suite written against the port and run here against its fake; the real adapter will run the same suite later; the dispatcher's retry and alert are tested with a fixed clock

**Check it:** AC-001-02, AC-001-04, AC-001-12. Run the `leave.Mailer` suite and the dispatcher tests.

**You should see:** one e-mail per event; with the fake failing, the e-mail waits and the alert fires after 1 hour.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-001): send status e-mails through an outbox, once each

A lost or doubled e-mail would undo the point of the use case.

Refs: UC-001, AC-001-02, AC-001-04, AC-001-12
```

**Next:** S-06, RequestLeaveService on the fakes.
### S-06 RequestLeaveService on the fakes

**Why:** The use case comes after its ports because it calls them.

**Where it sits:** leave · core (application service) behind driving port `leave.RequestLeave`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `leave.RequestLeave` with `showRequestForm` and `submitLeaveRequest`.
2. Write `RequestLeaveService` as the [design sequence](diagrams/uc-001-design-sequence.puml) shows: access check, employee, submit key, lock, check, submit, save with the outbox row, log.
3. Validate the fields first (AC-001-07); append one log entry for every saved request (AC-001-16).

**Test level:** unit: the service is core, so a unit test on the fakes proves the order of calls and the refusals

**Check it:** AC-001-07, AC-001-16. Run the service unit tests.

**You should see:** a wrong field saves nothing; each saved request has exactly one log entry.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-001): request leave through the leave.RequestLeave port

The flow runs on fakes before any adapter exists.

Refs: UC-001, AC-001-07, AC-001-16
```

**Next:** S-07, Wire it and run every criterion.
### S-07 Wire it and run every criterion

**Why:** The criteria are what the employee sees; this step proves them together.

**Where it sits:** composition root of `vacation-tracking`, with the in-memory adapters. It reaches another hexagon only through a declared port.

**What we do:**

1. Wire the service, the fakes, the dispatcher and a fixed clock in a test composition root.
2. Run `UC-001.feature` as executable scenarios; for AC-001-10 the fake `staff.SignedInUser` answers "no session".
3. AC-001-13 (2 seconds) and AC-001-14 (first-time users) run here only as smoke checks: their real proof needs the real adapters and the pilot, and stays open until then.

**Test level:** acceptance: the criteria are what the employee sees, so they run end to end through the driving port on in-memory adapters

**Check it:** AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-12, AC-001-13, AC-001-14, AC-001-15, AC-001-16. Run the acceptance suite tagged `@AC-001-`.

**You should see:** sixteen scenarios green; AC-001-13 and AC-001-14 marked as smoke checks.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-001): run every request-leave criterion end to end

The slice proves the rules check through every layer.

Refs: UC-001, AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-12, AC-001-13, AC-001-14, AC-001-15, AC-001-16
```

**Next:** the log, then `/vbench:verify` once the plan is built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-001 and its criteria, once a person approves them (today they are draft) |
| D2 Structure | the hexagons named in each step's Hexagon · port column; no new port beyond the [hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its design sequence and design class diagrams |
| D4 Code | S-01, S-02, S-03, S-04, S-05, S-06: behind the driving port, each class naming `Realises UC-001` |
| D5 Unit and integration | S-01, S-02, S-03, S-04, S-05, S-06; integration tests of the real adapters come with the adapter plan once OPEN-013 is decided |
| D6 System | S-07: every criterion run end to end on the in-memory adapters |
| D7 Static | the linter, the type checker and the whole suite, green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-07: every AC-001-NN named by a test |

## Findings and references

None: the research helper needs the web, and no web search was approved for this run. The patterns cited are those
of VBench's pattern library (`plugin/reference/patterns/`), not reopened here.

## Asked

Nobody could be asked in this run; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Which slice goes first? | UC-001 as a thin slice through every layer: the rules check is the biggest risk | assumed, not asked: UC-001 thin slice |
| 2026-12-25 | Seed employees and rules by fixtures until UC-009 and UC-007 are built? | yes | assumed, not asked: yes |
| 2026-12-25 | The adapters are not chosen (OPEN-013): stop before them and plan on in-memory adapters? | yes; `/vbench:adr` for each, later | assumed, not asked: yes, adapters left to a later plan |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-001 on this plan? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

No entries yet: the plan is proposed.

- `CR-001`, 2026-12-25, none. [CR-001](../../changes/CR-001-compliance-auditors.md) (compliance auditors) changes CTX-001, which NFR-001 and so this plan's use case rest on: the users now include about 5 compliance auditors. Read against every step: no step changes, because no step reads the list of users, the roles list or how long requests are kept, and auditors never ask for leave as auditors. Approved: not yet (CR-001's yes was assumed; nobody could be asked).
