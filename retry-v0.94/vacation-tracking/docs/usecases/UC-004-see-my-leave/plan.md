# Plan: UC-004 See my leave

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-004-see-my-leave` (lower case), made once the plan is approved.
**Proves:** AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-07 (from [UC-004.feature](UC-004.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The log at the bottom is kept as
you go, with the same step IDs.

## What we are building, and why

An employee sees each leave type's days left and every request of theirs in the window ([use case](README.md); REQ-001, REQ-004).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-001, REQ-004. Today they are draft; this plan waits for their approval and for
  UC-004's.
- The use cases it needs are done, from its `needs:` line: UC-001.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **none is chosen.** Every adapter on the
  [hexagons page](../../architecture/hexagons.md) waits for OPEN-013 (what the existing hardware and middleware
  offer), so this plan stops before the real adapters: `web`, `db`, `portal-sso`. `/vbench:adr` is offered for each; each gets
  its own plan step (integration level, the same contract suite) once decided.
- No service exists yet. The single deployable `vacation-tracking` (four modules) is scaffolded with its stack's skill
  before the first plan's S-01, once the stack is chosen (OPEN-013). This slice needs from the scaffold only the module
  layout, the test folders and the linter; a broker, metrics and an image are left out until a real adapter needs them.

## What this plan removed

- No cached read model: one query per page is enough until OPEN-012 says otherwise.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | BalanceCalculator: given, added, used, waiting, left | leave · core | unit | AC-004-01 | planned |
| S-02 | leave.LeaveRequests forEmployee, leave.RulesCheck entitlement | leave · `leave.LeaveRequests`, `leave.LeaveBalances`, `leave.RulesCheck` | contract | AC-004-02, AC-004-03, AC-004-04 | planned |
| S-03 | SeeMyLeaveService behind leave.SeeMyLeave | leave · core, `leave.SeeMyLeave` | unit | AC-004-05, AC-004-06 | planned |
| S-04 | in-memory wiring and the acceptance suite | leave · composition | acceptance | AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-07 | planned |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, `composition` for the wiring.

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The calculator first, then the queries, then the service and the wiring.

```mermaid
flowchart TD
  S01["S-01 calculator"] --> S02["S-02 queries"]
  S02["S-02 queries"] --> S03["S-03 use case"]
  S03["S-03 use case"] --> S04["S-04 wiring"]
```

## Patterns we use

### Read Model

**Pattern:** Read Model (a query shape, not a stored copy)
**Problem:** the page needs days given, added, used, waiting and left per leave type, a shape no single record holds.
**Candidates:** plain code first: assemble it in the page; the sum would be repeated in UC-002 and UC-010.
**Chosen:** one `BalanceCalculator` in the core, used by the three use cases, because the sum must agree everywhere.
**Look out for:** a stored copy is not built until speed demands it; if it is, it must be rebuilt from the requests.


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

### S-01 BalanceCalculator

**Why:** The sum is the heart of the page and shared with UC-002 and UC-010.

**Where it sits:** leave · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Extend `BalanceCalculator` with `left(entitlement, entries, requests)` returning the five figures per leave type.
2. Test AC-004-01's figures.

**Test level:** unit: the core calls nothing, so a plain unit test with a fixed clock proves it fast

**Check it:** AC-004-01. Run the calculator tests.

**You should see:** 22 given, 2 added, 5 used, 3 waiting, 16 left.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-004): sum a balance per leave type

One sum for every page.

Refs: UC-004, AC-004-01
```

**Next:** S-02, The queries.
### S-02 The queries

**Why:** The service reads through these ports.

**Where it sits:** leave · ports `leave.LeaveRequests` (add `forEmployee` with filters and the window), `leave.LeaveBalances`, `leave.RulesCheck` (add `entitlement`). It reaches another hexagon only through a declared port.

**What we do:**

1. Add the operations to each port, its fake and its contract suite.
2. Test the window's first day (AC-004-02), the filters (AC-004-03) and the breach words kept on a `RuleRefused` request (AC-004-04).

**Test level:** contract: one suite written against the port and run here against its fake; the real adapter will run the same suite later

**Check it:** AC-004-02, AC-004-03, AC-004-04. Run the contract suites.

**You should see:** requests before the first day of last year are not returned.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-004): query an employee's requests and entitlement

The page reads only through ports.

Refs: UC-004, AC-004-02, AC-004-03, AC-004-04
```

**Next:** S-03, SeeMyLeaveService on the fakes.
### S-03 SeeMyLeaveService on the fakes

**Why:** The service after its ports.

**Where it sits:** leave · core behind driving port `leave.SeeMyLeave`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the port with `viewMyLeave`.
2. Write the service; only the signed-in employee's data (AC-004-06); the empty message (AC-004-05).

**Test level:** unit: core, unit tests on fakes

**Check it:** AC-004-05, AC-004-06. Run the service tests.

**You should see:** asking for another employee returns nothing of theirs.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-004): show my leave through leave.SeeMyLeave

The flow on fakes.

Refs: UC-004, AC-004-05, AC-004-06
```

**Next:** S-04, Wire it and run every criterion.
### S-04 Wire it and run every criterion

**Why:** The criteria are what the employee sees.

**Where it sits:** composition root, in-memory adapters. It reaches another hexagon only through a declared port.

**What we do:**

1. Add the service to the test composition root.
2. Run `UC-004.feature`; AC-004-07 with the fake `staff.SignedInUser` answering "no session".

**Test level:** acceptance: the criteria are what the employee sees, so they run end to end through the driving port on in-memory adapters

**Check it:** AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-07. Run the acceptance suite tagged `@AC-004-`.

**You should see:** seven scenarios green.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-004): run every see-my-leave criterion end to end

The page is proved on in-memory data.

Refs: UC-004, AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-07
```

**Next:** the log, then `/vbench:verify` once the plan is built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-004 and its criteria, once a person approves them (today they are draft) |
| D2 Structure | the hexagons named in each step's Hexagon · port column; no new port beyond the [hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its design sequence and design class diagrams |
| D4 Code | S-01, S-02, S-03: behind the driving port, each class naming `Realises UC-004` |
| D5 Unit and integration | S-01, S-02, S-03; integration tests of the real adapters come with the adapter plan once OPEN-013 is decided |
| D6 System | S-04: every criterion run end to end on the in-memory adapters |
| D7 Static | the linter, the type checker and the whole suite, green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-04: every AC-004-NN named by a test |

## Findings and references

None: the research helper needs the web, and no web search was approved for this run. The patterns cited are those
of VBench's pattern library (`plugin/reference/patterns/`), not reopened here.

## Asked

Nobody could be asked in this run; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | The adapters are not chosen (OPEN-013): stop before them and plan on in-memory adapters? | yes; `/vbench:adr` for each, later | assumed, not asked: yes, adapters left to a later plan |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-004 on this plan? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

No entries yet: the plan is proposed.
