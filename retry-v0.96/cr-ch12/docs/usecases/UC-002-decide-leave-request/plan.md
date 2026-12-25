# Plan: UC-002 Decide a leave request

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-002-decide-leave-request` (lower case), made once the plan is approved.
**Proves:** AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09, AC-002-10, AC-002-11, AC-002-12 (from [UC-002.feature](UC-002.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The log at the bottom is kept as
you go, with the same step IDs.

## What we are building, and why

The approving manager approves or refuses a waiting request and the employee is told ([use case](README.md); REQ-003, REQ-005). It closes the one manual step the brief allows.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-003, REQ-005. Today they are draft; this plan waits for their approval and for
  UC-002's.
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

- No separate decision table: the ManagerDecision is a value inside the request.
- The waiting list reuses `leave.LeaveRequests`; no read model is built for it.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | LeaveRequest.decide: approver only, Pending only | leave · core | unit | AC-002-03, AC-002-05, AC-002-09, AC-002-11 | planned |
| S-02 | leave.LeaveRequests waitingFor, BalanceCalculator | leave · `leave.LeaveRequests`, `leave.LeaveBalances` | contract | AC-002-01, AC-002-02, AC-002-12 | planned |
| S-03 | DecideRequestService behind leave.DecideRequest | leave · core, `leave.DecideRequest` | unit | AC-002-06, AC-002-08 | planned |
| S-04 | in-memory wiring and the acceptance suite | leave · composition | acceptance | AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09, AC-002-10, AC-002-11, AC-002-12 | planned |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, `composition` for the wiring.

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The decision rule first, then the ports it adds to, then the service, then the wiring.

```mermaid
flowchart TD
  S01["S-01 decide"] --> S02["S-02 queries"]
  S02["S-02 queries"] --> S03["S-03 use case"]
  S03["S-03 use case"] --> S04["S-04 wiring"]
```

## Patterns we use

### Optimistic Offline Lock (version check)

**Pattern:** Optimistic lock on the aggregate's version
**Problem:** two people may change the same record at the same moment (a decision and a withdrawal; two clerks), and
neither may silently overwrite the other.
**Candidates:** plain code first: last write wins, which loses a decision. A pessimistic lock held while a page is
open: blocks people who walk away.
**Chosen:** a `version` checked on save, because collisions are rare and a "look again" message is cheap.
**Look out for:** the refusal must name what changed; retries must re-read, never re-send the old version.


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

### S-01 LeaveRequest.decide and ManagerDecision

**Why:** RULE-004 is the request's own guard, so it is proved before any port.

**Where it sits:** leave · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Add `decide(by, outcome, comment)` to `LeaveRequest`, making a `ManagerDecision`.
2. Test approve, refuse, each state that refuses (AC-002-05), the same decision twice (AC-002-09) and a 501-character comment (AC-002-11).

**Test level:** unit: the core calls nothing, so a plain unit test with a fixed clock proves it fast

**Check it:** AC-002-03, AC-002-05, AC-002-09, AC-002-11. Run the `LeaveRequest` unit tests.

**You should see:** the decision is set once; every other state is left as it was.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-002): let the approver decide a waiting request

RULE-004 guarded by the request itself.

Refs: UC-002, AC-002-03, AC-002-05, AC-002-09, AC-002-11
```

**Next:** S-02, Waiting list and balance after.
### S-02 Waiting list and balance after

**Why:** The manager's list and the balance after are reads the service needs from existing ports.

**Where it sits:** leave · ports `leave.LeaveRequests` (add `waitingFor`, `find`) and `leave.LeaveBalances`; domain `BalanceCalculator`. It reaches another hexagon only through a declared port.

**What we do:**

1. Add `waitingFor(approver)` (oldest first) and `find(id)` to the port, its fake and its contract suite.
2. Write `BalanceCalculator.leftAfter` with unit tests for AC-002-02.
3. Add the version check to `save` in the contract suite: a stale save is refused.

**Test level:** contract: one suite written against the port and run here against its fake; the real adapter will run the same suite later

**Check it:** AC-002-01, AC-002-02, AC-002-12. Run the `leave.LeaveRequests` contract suite and the calculator tests.

**You should see:** the list holds only the manager's `Pending` requests, oldest first; a stale save is refused.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-002): list requests waiting for a manager, with the balance after

The manager needs the list and the balance to decide.

Refs: UC-002, AC-002-01, AC-002-02, AC-002-12
```

**Next:** S-03, DecideRequestService on the fakes.
### S-03 DecideRequestService on the fakes

**Why:** The service comes after the ports it calls.

**Where it sits:** leave · core behind driving port `leave.DecideRequest`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `leave.DecideRequest` with `listWaitingRequests`, `showRequest`, `decideLeaveRequest`.
2. Write the service as the [design sequence](diagrams/uc-002-design-sequence.puml) shows; answer "not found" for a request that is not the manager's (AC-002-06); log each decision (AC-002-08); record the outbox row.

**Test level:** unit: core, so a unit test on fakes proves the calls and the refusals

**Check it:** AC-002-06, AC-002-08. Run the service unit tests.

**You should see:** another manager or the employee gets "not found"; each decision has one log entry.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-002): decide a request through leave.DecideRequest

The flow runs on fakes.

Refs: UC-002, AC-002-06, AC-002-08
```

**Next:** S-04, Wire it and run every criterion.
### S-04 Wire it and run every criterion

**Why:** The criteria are what the manager and employee see.

**Where it sits:** composition root, in-memory adapters, UC-001's outbox dispatcher. It reaches another hexagon only through a declared port.

**What we do:**

1. Add the service to the test composition root.
2. Run `UC-002.feature`; the e-mails of AC-002-04 and AC-002-07 go through UC-001's outbox and the fake `leave.Mailer`.

**Test level:** acceptance: the criteria are what the employee sees, so they run end to end through the driving port on in-memory adapters

**Check it:** AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09, AC-002-10, AC-002-11, AC-002-12. Run the acceptance suite tagged `@AC-002-`.

**You should see:** twelve scenarios green.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-002): run every decide criterion end to end

The decision is proved with its e-mails.

Refs: UC-002, AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09, AC-002-10, AC-002-11, AC-002-12
```

**Next:** the log, then `/vbench:verify` once the plan is built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-002 and its criteria, once a person approves them (today they are draft) |
| D2 Structure | the hexagons named in each step's Hexagon · port column; no new port beyond the [hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its design sequence and design class diagrams |
| D4 Code | S-01, S-02, S-03: behind the driving port, each class naming `Realises UC-002` |
| D5 Unit and integration | S-01, S-02, S-03; integration tests of the real adapters come with the adapter plan once OPEN-013 is decided |
| D6 System | S-04: every criterion run end to end on the in-memory adapters |
| D7 Static | the linter, the type checker and the whole suite, green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-04: every AC-002-NN named by a test |

## Findings and references

None: the research helper needs the web, and no web search was approved for this run. The patterns cited are those
of VBench's pattern library (`plugin/reference/patterns/`), not reopened here.

## Asked

Nobody could be asked in this run; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | The adapters are not chosen (OPEN-013): stop before them and plan on in-memory adapters? | yes; `/vbench:adr` for each, later | assumed, not asked: yes, adapters left to a later plan |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-002 on this plan? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

No entries yet: the plan is proposed.
