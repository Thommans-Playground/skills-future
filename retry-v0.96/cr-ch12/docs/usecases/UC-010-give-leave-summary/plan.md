# Plan: UC-010 Give a leave summary

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-010-give-leave-summary` (lower case), made once the plan is approved.
**Proves:** AC-010-01, AC-010-02, AC-010-03, AC-010-04, AC-010-05, AC-010-06 (from [UC-010.feature](UC-010.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The log at the bottom is kept as
you go, with the same step IDs.

## What we are building, and why

Authorised internal systems get an employee's balances and approved leave in one documented shape ([use case](README.md); REQ-010).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-010. Today they are draft; this plan waits for their approval and for
  UC-010's.
- The use cases it needs are done, from its `needs:` line: UC-001.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **none is chosen.** Every adapter on the
  [hexagons page](../../architecture/hexagons.md) waits for OPEN-013 (what the existing hardware and middleware
  offer), so this plan stops before the real adapters: `summary-api` (framework and credential scheme open: OPEN-013), `db`. `/vbench:adr` is offered for each; each gets
  its own plan step (integration level, the same contract suite) once decided.
- No service exists yet. The single deployable `vacation-tracking` (four modules) is scaffolded with its stack's skill
  before the first plan's S-01, once the stack is chosen (OPEN-013). This slice needs from the scaffold only the module
  layout, the test folders and the linter; a broker, metrics and an image are left out until a real adapter needs them.

## What this plan removed

- No copy of the data for the summary: it reuses `BalanceCalculator` and the request queries.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | LeaveSummary.forOutsideSystem: sick leave as absent | leave · core | unit | AC-010-02, AC-010-05, AC-010-06 | planned |
| S-02 | leave.StaffDirectory byNumber, leave.LeaveRequests approvedFor | leave · `leave.StaffDirectory`, `leave.LeaveRequests` | contract | AC-010-01 | planned |
| S-03 | GiveLeaveSummaryService behind leave.GiveLeaveSummary | leave · core, `leave.GiveLeaveSummary` | unit | AC-010-03 | planned |
| S-04 | in-memory wiring and the acceptance suite | leave · composition | acceptance | AC-010-01, AC-010-02, AC-010-03, AC-010-04, AC-010-05, AC-010-06 | planned |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, `composition` for the wiring.

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The summary shape first, then the queries, the service and the wiring.

```mermaid
flowchart TD
  S01["S-01 summary"] --> S02["S-02 queries"]
  S02["S-02 queries"] --> S03["S-03 use case"]
  S03["S-03 use case"] --> S04["S-04 wiring"]
```

## Patterns we use

### Open Host Service

**Pattern:** Open Host Service with a Published Language
**Problem:** several systems, not yet named (OPEN-009), read the same leave data.
**Candidates:** plain code: one export per system; each would need its own change.
**Chosen:** one documented contract, because the callers are unknown.
**Look out for:** a change to the contract needs a version; the contract is written with the service scaffold.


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

### S-01 LeaveSummary for outside systems

**Why:** NFR-013 is decided in one place.

**Where it sits:** leave · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `LeaveSummary.forOutsideSystem(balances, entitlement, requests)`.
2. Test sick leave as "absent", the window and the leaver mark.

**Test level:** unit: the core calls nothing, so a plain unit test with a fixed clock proves it fast

**Check it:** AC-010-02, AC-010-05, AC-010-06. Run the summary tests.

**You should see:** no leave type on sick leave.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-010): shape a leave summary for other systems

Sick leave stays private.

Refs: UC-010, AC-010-02, AC-010-05, AC-010-06
```

**Next:** S-02, The queries.
### S-02 The queries

**Why:** The service reads through these.

**Where it sits:** leave · ports `leave.StaffDirectory` (add `byNumber`), `leave.LeaveRequests` (add `approvedFor`). It reaches another hexagon only through a declared port.

**What we do:**

1. Add the operations to the ports, fakes and contract suites.

**Test level:** contract: one suite written against the port and run here against its fake; the real adapter will run the same suite later

**Check it:** AC-010-01. Run the contract suites.

**You should see:** only `Approved` requests returned.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-010): find an employee by number and their approved leave

Reads only.

Refs: UC-010, AC-010-01
```

**Next:** S-03, GiveLeaveSummaryService on the fakes.
### S-03 GiveLeaveSummaryService on the fakes

**Why:** The service after its ports.

**Where it sits:** leave · core behind driving port `leave.GiveLeaveSummary`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the port.
2. Write the service; refuse unknown callers, unknown numbers and years outside the window (AC-010-03).

**Test level:** unit: core, unit tests on fakes

**Check it:** AC-010-03. Run the service tests.

**You should see:** each refusal returns no leave data.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-010): give a summary through leave.GiveLeaveSummary

The flow on fakes.

Refs: UC-010, AC-010-03
```

**Next:** S-04, Wire it and run every criterion.
### S-04 Wire it and run every criterion

**Why:** The criteria are what the calling systems receive.

**Where it sits:** composition root, in-memory adapters. It reaches another hexagon only through a declared port.

**What we do:**

1. Add the service to the test composition root.
2. Run `UC-010.feature`. AC-010-04 (1 second) runs only as a smoke check until the real adapters exist.

**Test level:** acceptance: the criteria are what the employee sees, so they run end to end through the driving port on in-memory adapters

**Check it:** AC-010-01, AC-010-02, AC-010-03, AC-010-04, AC-010-05, AC-010-06. Run the acceptance suite tagged `@AC-010-`.

**You should see:** six scenarios green; AC-010-04 marked as a smoke check.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-010): run every summary criterion end to end

Proved on in-memory data.

Refs: UC-010, AC-010-01, AC-010-02, AC-010-03, AC-010-04, AC-010-05, AC-010-06
```

**Next:** the log, then `/vbench:verify` once the plan is built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-010 and its criteria, once a person approves them (today they are draft) |
| D2 Structure | the hexagons named in each step's Hexagon · port column; no new port beyond the [hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its design sequence and design class diagrams |
| D4 Code | S-01, S-02, S-03: behind the driving port, each class naming `Realises UC-010` |
| D5 Unit and integration | S-01, S-02, S-03; integration tests of the real adapters come with the adapter plan once OPEN-013 is decided |
| D6 System | S-04: every criterion run end to end on the in-memory adapters |
| D7 Static | the linter, the type checker and the whole suite, green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-04: every AC-010-NN named by a test |

## Findings and references

None: the research helper needs the web, and no web search was approved for this run. The patterns cited are those
of VBench's pattern library (`plugin/reference/patterns/`), not reopened here.

## Asked

Nobody could be asked in this run; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | The adapters are not chosen (OPEN-013): stop before them and plan on in-memory adapters? | yes; `/vbench:adr` for each, later | assumed, not asked: yes, adapters left to a later plan |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-010 on this plan? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

No entries yet: the plan is proposed.
