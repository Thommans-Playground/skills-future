# Plan: UC-008 Adjust an employee's leave data

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-008-adjust-employee-leave-data` (lower case), made once the plan is approved.
**Proves:** AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09 (from [UC-008.feature](UC-008.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The log at the bottom is kept as
you go, with the same step IDs.

## What we are building, and why

HR corrects a balance or sets whether an employee needs approval ([use case](README.md); REQ-006, REQ-003, REQ-009).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-006, REQ-003, REQ-009. Today they are draft; this plan waits for their approval and for
  UC-008's.
- The use cases it needs are done, from its `needs:` line: UC-009 (employees); until it is built, the staff fixture.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **none is chosen.** Every adapter on the
  [hexagons page](../../architecture/hexagons.md) waits for OPEN-013 (what the existing hardware and middleware
  offer), so this plan stops before the real adapters: `web`, `db`. `/vbench:adr` is offered for each; each gets
  its own plan step (integration level, the same contract suite) once decided.
- No service exists yet. The single deployable `vacation-tracking` (four modules) is scaffolded with its stack's skill
  before the first plan's S-01, once the stack is chosen (OPEN-013). This slice needs from the scaffold only the module
  layout, the test folders and the linter; a broker, metrics and an image are left out until a real adapter needs them.

## What this plan removed

- The mark is passed to staff through the existing `leave.StaffDirectory` port; no new port between the hexagons.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | LeaveBalance.adjust: half days, reason, below zero allowed | leave · core | unit | AC-008-02, AC-008-03, AC-008-04 | planned |
| S-02 | leave.StaffDirectory search and setApprovalMark; staff.SetApprovalMark; LeaveBalances version | leave · `leave.StaffDirectory`, `leave.LeaveBalances`; staff · `staff.SetApprovalMark` | contract | AC-008-01, AC-008-06, AC-008-08, AC-008-09 | planned |
| S-03 | AdjustLeaveDataService behind leave.AdjustLeaveData | leave · core, `leave.AdjustLeaveData` | unit | AC-008-05, AC-008-07 | planned |
| S-04 | in-memory wiring and the acceptance suite | leave · composition | acceptance | AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09 | planned |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, `composition` for the wiring.

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The balance rule first, then the ports, the service and the wiring.

```mermaid
flowchart TD
  S01["S-01 adjust"] --> S02["S-02 ports"]
  S02["S-02 ports"] --> S03["S-03 use case"]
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

### S-01 LeaveBalance.adjust

**Why:** The balance holds its entries.

**Where it sits:** leave · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Add `adjust(days, reason, by, key)` to `LeaveBalance`.
2. Test +3, -2 to below zero with the warning, and the refusals.

**Test level:** unit: the core calls nothing, so a plain unit test with a fixed clock proves it fast

**Check it:** AC-008-02, AC-008-03, AC-008-04. Run the `LeaveBalance` tests.

**You should see:** -1 day left with the warning.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-008): adjust a leave balance with a reason

Corrections are entries, never edits.

Refs: UC-008, AC-008-02, AC-008-03, AC-008-04
```

**Next:** S-02, Employee search, mark and stale save.
### S-02 Employee search, mark and stale save

**Why:** The service needs these, and the mark lives in staff.

**Where it sits:** leave · ports `leave.StaffDirectory` (add `search`, `setApprovalMark`), `leave.LeaveBalances`; staff · driving port `staff.SetApprovalMark`. It reaches another hexagon only through a declared port.

**What we do:**

1. Add the operations to the ports, fakes and contract suites; `staff-call` passes the mark to `staff.SetApprovalMark`.
2. Test the adjust key (AC-008-08) and the stale save (AC-008-09); the mark changes only later requests (AC-008-06).

**Test level:** contract: one suite written against the port and run here against its fake; the real adapter will run the same suite later

**Check it:** AC-008-01, AC-008-06, AC-008-08, AC-008-09. Run the contract suites.

**You should see:** a second save with the same key adds nothing; a stale save is refused.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-008): search employees and set the approval mark

The mark is staff's.

Refs: UC-008, AC-008-01, AC-008-06, AC-008-08, AC-008-09
```

**Next:** S-03, AdjustLeaveDataService on the fakes.
### S-03 AdjustLeaveDataService on the fakes

**Why:** The service after its ports.

**Where it sits:** leave · core behind driving port `leave.AdjustLeaveData`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the port.
2. Write the service: HR clerks only, never their own record (AC-008-07); per-employee lock; log (AC-008-05).

**Test level:** unit: core, unit tests on fakes

**Check it:** AC-008-05, AC-008-07. Run the service tests.

**You should see:** the clerk's own record and a manager are refused.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-008): adjust leave data through leave.AdjustLeaveData

The flow on fakes.

Refs: UC-008, AC-008-05, AC-008-07
```

**Next:** S-04, Wire it and run every criterion.
### S-04 Wire it and run every criterion

**Why:** The criteria are what HR sees.

**Where it sits:** composition root, in-memory adapters. It reaches another hexagon only through a declared port.

**What we do:**

1. Add the service to the test composition root.
2. Run `UC-008.feature`; AC-008-06 submits through UC-001's service.

**Test level:** acceptance: the criteria are what the employee sees, so they run end to end through the driving port on in-memory adapters

**Check it:** AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09. Run the acceptance suite tagged `@AC-008-`.

**You should see:** nine scenarios green.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-008): run every adjust criterion end to end

Proved on in-memory data.

Refs: UC-008, AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09
```

**Next:** the log, then `/vbench:verify` once the plan is built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-008 and its criteria, once a person approves them (today they are draft) |
| D2 Structure | the hexagons named in each step's Hexagon · port column; no new port beyond the [hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its design sequence and design class diagrams |
| D4 Code | S-01, S-02, S-03: behind the driving port, each class naming `Realises UC-008` |
| D5 Unit and integration | S-01, S-02, S-03; integration tests of the real adapters come with the adapter plan once OPEN-013 is decided |
| D6 System | S-04: every criterion run end to end on the in-memory adapters |
| D7 Static | the linter, the type checker and the whole suite, green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-04: every AC-008-NN named by a test |

## Findings and references

None: the research helper needs the web, and no web search was approved for this run. The patterns cited are those
of VBench's pattern library (`plugin/reference/patterns/`), not reopened here.

## Asked

Nobody could be asked in this run; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | The adapters are not chosen (OPEN-013): stop before them and plan on in-memory adapters? | yes; `/vbench:adr` for each, later | assumed, not asked: yes, adapters left to a later plan |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-008 on this plan? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

No entries yet: the plan is proposed.
