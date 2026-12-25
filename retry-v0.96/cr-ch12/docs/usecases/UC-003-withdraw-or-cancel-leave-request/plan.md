# Plan: UC-003 Withdraw or cancel a leave request

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-003-withdraw-or-cancel-leave-request` (lower case), made once the plan is approved.
**Proves:** AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08 (from [UC-003.feature](UC-003.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The log at the bottom is kept as
you go, with the same step IDs.

## What we are building, and why

An employee takes back a request their plans no longer need, and its days are free again ([use case](README.md); REQ-013).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-013. Today they are draft; this plan waits for their approval and for
  UC-003's.
- The use cases it needs are done, from its `needs:` line: UC-001.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **none is chosen.** Every adapter on the
  [hexagons page](../../architecture/hexagons.md) waits for OPEN-013 (what the existing hardware and middleware
  offer), so this plan stops before the real adapters: `web`, `db`, `email`. `/vbench:adr` is offered for each; each gets
  its own plan step (integration level, the same contract suite) once decided.
- No service exists yet. The single deployable `vacation-tracking` (four modules) is scaffolded with its stack's skill
  before the first plan's S-01, once the stack is chosen (OPEN-013). This slice needs from the scaffold only the module
  layout, the test folders and the linter; a broker, metrics and an image are left out until a real adapter needs them.

## What this plan removed

- No refund entry in the balance: the days come back because only `Pending` and `Approved` requests count.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | LeaveRequest.withdraw, cancel with RULE-007 | leave · core | unit | AC-003-01, AC-003-02, AC-003-03, AC-003-04 | planned |
| S-02 | leave.Clock with a fixed fake | leave · `leave.Clock` | contract | AC-003-04 | planned |
| S-03 | TakeBackRequestService behind leave.TakeBackRequest | leave · core, `leave.TakeBackRequest` | unit | AC-003-06, AC-003-07, AC-003-08 | planned |
| S-04 | in-memory wiring and the acceptance suite | leave · composition | acceptance | AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08 | planned |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, `composition` for the wiring.

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The two moves first, then the clock port they need, then the service and the wiring.

```mermaid
flowchart TD
  S01["S-01 withdraw, cancel"] --> S02["S-02 clock"]
  S02["S-02 clock"] --> S03["S-03 use case"]
  S03["S-03 use case"] --> S04["S-04 wiring"]
```

## Patterns we use

No new pattern: this use case reuses the shared mechanisms of the [hexagons page](../../architecture/hexagons.md) (optimistic version check, the activity log, refusals). That is a fine answer.

## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, comments that restate a rule's code instead of naming the RULE- or LeaveRule kind
it enforces and why it sits where it does; they go stale when HR's rule values change.
**Where it applies:** S-01, S-03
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

### S-01 withdraw and cancel on LeaveRequest

**Why:** RULE-007 is the request's guard.

**Where it sits:** leave · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Add `withdraw(today)` and `cancel(today)` to `LeaveRequest`.
2. Test withdraw while `Pending`, cancel before the first day, withdraw an `Approved` request (refused), and the three dates of AC-003-04.

**Test level:** unit: the core calls nothing, so a plain unit test with a fixed clock proves it fast

**Check it:** AC-003-01, AC-003-02, AC-003-03, AC-003-04. Run the `LeaveRequest` unit tests.

**You should see:** each refused move leaves the request as it was.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-003): withdraw a waiting request or cancel approved leave before it starts

RULE-007 in the request.

Refs: UC-003, AC-003-01, AC-003-02, AC-003-03, AC-003-04
```

**Next:** S-02, The clock port.
### S-02 The clock port

**Why:** "Before its first day" needs today from one testable place.

**Where it sits:** leave · port `leave.Clock` (call). It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `leave.Clock.today()`, a fixed fake and a contract suite (it returns a date; the system clock adapter later runs the same suite).

**Test level:** contract: one suite written against the port and run here against its fake; the real adapter will run the same suite later

**Check it:** AC-003-04. Run the clock contract suite.

**You should see:** the fixed fake returns the date it was given.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-003): give leave one testable clock

Cancellation depends on today.

Refs: UC-003, AC-003-04
```

**Next:** S-03, TakeBackRequestService on the fakes.
### S-03 TakeBackRequestService on the fakes

**Why:** The service comes after its ports.

**Where it sits:** leave · core behind driving port `leave.TakeBackRequest`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the port with `withdrawLeaveRequest` and `cancelLeaveRequest`.
2. Write the service: lock the employee, find, move, save with the version check (AC-003-06), log (AC-003-07); "not found" for another employee's request (AC-003-08).

**Test level:** unit: core, so unit tests on fakes

**Check it:** AC-003-06, AC-003-07, AC-003-08. Run the service unit tests.

**You should see:** a withdrawal after the manager's approval is refused with the version check.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-003): take back a request through leave.TakeBackRequest

The flow on fakes.

Refs: UC-003, AC-003-06, AC-003-07, AC-003-08
```

**Next:** S-04, Wire it and run every criterion.
### S-04 Wire it and run every criterion

**Why:** The criteria are what the employee sees.

**Where it sits:** composition root, in-memory adapters. It reaches another hexagon only through a declared port.

**What we do:**

1. Add the service to the test composition root.
2. Run `UC-003.feature`; AC-003-05's confirmation goes through the outbox.

**Test level:** acceptance: the criteria are what the employee sees, so they run end to end through the driving port on in-memory adapters

**Check it:** AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08. Run the acceptance suite tagged `@AC-003-`.

**You should see:** eight scenarios green.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-003): run every withdraw and cancel criterion end to end

Proved with the balance and the e-mail.

Refs: UC-003, AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08
```

**Next:** the log, then `/vbench:verify` once the plan is built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-003 and its criteria, once a person approves them (today they are draft) |
| D2 Structure | the hexagons named in each step's Hexagon · port column; no new port beyond the [hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its design sequence and design class diagrams |
| D4 Code | S-01, S-02, S-03: behind the driving port, each class naming `Realises UC-003` |
| D5 Unit and integration | S-01, S-02, S-03; integration tests of the real adapters come with the adapter plan once OPEN-013 is decided |
| D6 System | S-04: every criterion run end to end on the in-memory adapters |
| D7 Static | the linter, the type checker and the whole suite, green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-04: every AC-003-NN named by a test |

## Findings and references

None: the research helper needs the web, and no web search was approved for this run. The patterns cited are those
of VBench's pattern library (`plugin/reference/patterns/`), not reopened here.

## Asked

Nobody could be asked in this run; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | The adapters are not chosen (OPEN-013): stop before them and plan on in-memory adapters? | yes; `/vbench:adr` for each, later | assumed, not asked: yes, adapters left to a later plan |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-003 on this plan? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

No entries yet: the plan is proposed.
