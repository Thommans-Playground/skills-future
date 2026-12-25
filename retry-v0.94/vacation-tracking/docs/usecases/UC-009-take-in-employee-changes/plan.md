# Plan: UC-009 Take in employee changes from HR

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-009-take-in-employee-changes` (lower case), made once the plan is approved.
**Proves:** AC-009-01, AC-009-02, AC-009-03, AC-009-04, AC-009-05, AC-009-06, AC-009-07, AC-009-08, AC-009-09, AC-009-10, AC-009-11 (from [UC-009.feature](UC-009.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The log at the bottom is kept as
you go, with the same step IDs.

## What we are building, and why

Every night the application takes in joiners, leavers and changes from HR's legacy systems; a record it cannot use changes nothing and reaches the administrator ([use case](README.md); REQ-011, REQ-015). It replaces the staff fixture used by the earlier plans.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-011, REQ-015. Today they are draft; this plan waits for their approval and for
  UC-009's.
- The use cases it needs are done, from its `needs:` line: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **none is chosen.** Every adapter on the
  [hexagons page](../../architecture/hexagons.md) waits for OPEN-013 (what the existing hardware and middleware
  offer), so this plan stops before the real adapters: `hr-feed` (the anti-corruption layer itself: its format waits for OPEN-003 and OPEN-013), `db`, `scheduler`, `alerts`. `/vbench:adr` is offered for each; each gets
  its own plan step (integration level, the same contract suite) once decided.
- No service exists yet. The single deployable `vacation-tracking` (four modules) is scaffolded with its stack's skill
  before the first plan's S-01, once the stack is chosen (OPEN-013). This slice needs from the scaffold only the module
  layout, the test folders and the linter; a broker, metrics and an image are left out until a real adapter needs them.
- This plan builds the anti-corruption layer's translation rules only once a sample of the legacy records exists (OPEN-003); until then `staff.HrFeed`'s fake gives records already in the staff model.

## What this plan removed

- No message broker between staff and leave: one process, so the outbox is dispatched in process.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Employee rules: known site and manager | staff · core | unit | AC-009-01, AC-009-02, AC-009-03, AC-009-04 | planned |
| S-02 | staff.HrFeed, staff.Employees with run log, staff.Alerts | staff · `staff.HrFeed`, `staff.Employees`, `staff.Alerts` | contract | AC-009-05, AC-009-10 | planned |
| S-03 | ImportEmployeeChangesService behind staff.ImportEmployeeChanges | staff · core, `staff.ImportEmployeeChanges` | unit | AC-009-06, AC-009-07 | planned |
| S-04 | EmployeeChangedHandler behind leave.OnEmployeeChanged | leave · core, `leave.OnEmployeeChanged` | unit | AC-009-08, AC-009-09, AC-009-11 | planned |
| S-05 | in-memory wiring and the acceptance suite | staff · composition | acceptance | AC-009-01, AC-009-02, AC-009-03, AC-009-04, AC-009-05, AC-009-06, AC-009-07, AC-009-08, AC-009-09, AC-009-10, AC-009-11 | planned |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, `composition` for the wiring.

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The Employee rules first, then the feed and repository ports, the import service, leave's handler, and the wiring.

```mermaid
flowchart TD
  S01["S-01 employee"] --> S02["S-02 ports"]
  S02["S-02 ports"] --> S03["S-03 import"]
  S03["S-03 import"] --> S04["S-04 handler"]
  S04["S-04 handler"] --> S05["S-05 wiring"]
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

### Anti-Corruption Layer

**Pattern:** Anti-Corruption Layer
**Problem:** the legacy systems' field names and codes must not leak into staff's model.
**Candidates:** plain code: read the legacy fields in the service; every legacy change would ripple inwards.
**Chosen:** an ACL in the `hr-feed` adapter behind `staff.HrFeed`, because the legacy format is unknown and will change.
**Look out for:** the translation is planned when a sample exists (OPEN-003).

### Idempotent Consumer

**Pattern:** Idempotent Consumer
**Problem:** a restarted run or a re-sent event must not take a change in twice.
**Candidates:** plain code: trust each run to finish once; a crash would double joiners.
**Chosen:** the run log keyed by run date and record key, and handled event IDs in leave.
**Look out for:** the keys must come from HR's records, not from the run.


## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, comments that restate a rule's code instead of naming the RULE- or LeaveRule kind
it enforces and why it sits where it does; they go stale when HR's rule values change.
**Where it applies:** S-01, S-03, S-04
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

### S-01 Employee join, change, leave

**Why:** The employee guards its own data.

**Where it sits:** staff · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `Employee.join`, `change`, `leave`, each publishing `EmployeeChanged`.
2. Test the moves and the four refusals of AC-009-04.

**Test level:** unit: the core calls nothing, so a plain unit test with a fixed clock proves it fast

**Check it:** AC-009-01, AC-009-02, AC-009-03, AC-009-04. Run the `Employee` tests.

**You should see:** an unknown site or manager is refused; the employee is unchanged.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-009): take an employee in, change or set them Left

Staff guards its data.

Refs: UC-009, AC-009-01, AC-009-02, AC-009-03, AC-009-04
```

**Next:** S-02, Feed, repository and alerts ports.
### S-02 Feed, repository and alerts ports

**Why:** The import calls these.

**Where it sits:** staff · ports `staff.HrFeed`, `staff.Employees` (with the run log and outbox), `staff.Alerts`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the ports, fakes and contract suites.
2. Test the run log: a record taken in is skipped on a restart (AC-009-10); refused records are kept with their reason (AC-009-05).

**Test level:** contract: one suite written against the port and run here against its fake; the real adapter will run the same suite later

**Check it:** AC-009-05, AC-009-10. Run the contract suites.

**You should see:** a restarted run takes in only the remaining records.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-009): read the HR feed and keep employees with a run log

The run is restartable.

Refs: UC-009, AC-009-05, AC-009-10
```

**Next:** S-03, ImportEmployeeChangesService on the fakes.
### S-03 ImportEmployeeChangesService on the fakes

**Why:** The import after its ports.

**Where it sits:** staff · core behind driving port `staff.ImportEmployeeChanges`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the port.
2. Write the service as the [design sequence](diagrams/uc-009-design-sequence.puml) shows; alert at 06:00 if the feed never answered and at 07:00 if the run is not finished (AC-009-07); a change made one day is in by 07:00 the next working day on the fixed clock (AC-009-06).

**Test level:** unit: core, unit tests on fakes with a fixed clock

**Check it:** AC-009-06, AC-009-07. Run the service tests.

**You should see:** the alerts fire at 06:00 and 07:00 on the fixed clock.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-009): import employee changes through staff.ImportEmployeeChanges

The nightly flow on fakes.

Refs: UC-009, AC-009-06, AC-009-07
```

**Next:** S-04, Leave reacts to employee.changed.
### S-04 Leave reacts to employee.changed

**Why:** Leave reacts without staff calling it.

**Where it sits:** leave · core behind driving port `leave.OnEmployeeChanged` (event). It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the port.
2. Write the handler: balances for a joiner (AC-009-08), `LeaveRequest.reassign` for a new approver with the outbox e-mail (AC-009-09), `withdrawForLeaver` for a leaver (AC-009-11); ignore an event already handled.

**Test level:** unit: core, unit tests on fakes

**Check it:** AC-009-08, AC-009-09, AC-009-11. Run the handler tests.

**You should see:** an event handled twice changes nothing the second time.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-009): react to employee.changed in leave

Waiting requests follow the approver.

Refs: UC-009, AC-009-08, AC-009-09, AC-009-11
```

**Next:** S-05, Wire it and run every criterion.
### S-05 Wire it and run every criterion

**Why:** The criteria are what employees, managers and the administrator see.

**Where it sits:** composition root, in-memory adapters, the in-process outbox dispatcher; the timer is called by the test. It reaches another hexagon only through a declared port.

**What we do:**

1. Wire staff, leave and audit with the fakes; replace the staff fixture of earlier plans with this module.
2. Run `UC-009.feature`. AC-009-06 runs on the fixed clock; its real proof needs the real feed.

**Test level:** acceptance: the criteria are what the employee sees, so they run end to end through the driving port on in-memory adapters

**Check it:** AC-009-01, AC-009-02, AC-009-03, AC-009-04, AC-009-05, AC-009-06, AC-009-07, AC-009-08, AC-009-09, AC-009-10, AC-009-11. Run the acceptance suite tagged `@AC-009-`.

**You should see:** eleven scenarios green; the earlier plans' suites still green without the fixture.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-009): run every HR feed criterion end to end

Employee data comes from HR, not a fixture.

Refs: UC-009, AC-009-01, AC-009-02, AC-009-03, AC-009-04, AC-009-05, AC-009-06, AC-009-07, AC-009-08, AC-009-09, AC-009-10, AC-009-11
```

**Next:** the log, then `/vbench:verify` once the plan is built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-009 and its criteria, once a person approves them (today they are draft) |
| D2 Structure | the hexagons named in each step's Hexagon · port column; no new port beyond the [hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its design sequence and design class diagrams |
| D4 Code | S-01, S-02, S-03, S-04: behind the driving port, each class naming `Realises UC-009` |
| D5 Unit and integration | S-01, S-02, S-03, S-04; integration tests of the real adapters come with the adapter plan once OPEN-013 is decided |
| D6 System | S-05: every criterion run end to end on the in-memory adapters |
| D7 Static | the linter, the type checker and the whole suite, green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-05: every AC-009-NN named by a test |

## Findings and references

None: the research helper needs the web, and no web search was approved for this run. The patterns cited are those
of VBench's pattern library (`plugin/reference/patterns/`), not reopened here.

## Asked

Nobody could be asked in this run; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Until the legacy format is known (OPEN-003), plan the HR feed on a fake that gives staff records? | yes | assumed, not asked: yes |
| 2026-12-25 | The adapters are not chosen (OPEN-013): stop before them and plan on in-memory adapters? | yes; `/vbench:adr` for each, later | assumed, not asked: yes, adapters left to a later plan |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-009 on this plan? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

No entries yet: the plan is proposed.
