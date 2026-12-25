# Plan: UC-005 Override a rule refusal

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-005-override-rule-refusal` (lower case), made once the plan is approved.
**Proves:** AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07, AC-005-08, AC-005-09 (from [UC-005.feature](UC-005.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The log at the bottom is kept as
you go, with the same step IDs.

## What we are building, and why

HR lets a refused request go on, with the reason on record ([use case](README.md); REQ-007, REQ-009).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-007, REQ-009. Today they are draft; this plan waits for their approval and for
  UC-005's.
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

- The override reuses UC-001's approver lookup, outbox and log; nothing new beyond the move itself.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | LeaveRequest.override with RULE-005 | leave · core | unit | AC-005-02, AC-005-03, AC-005-04, AC-005-05 | planned |
| S-02 | leave.LeaveRequests refused(employee) | leave · `leave.LeaveRequests` | contract | AC-005-01 | planned |
| S-03 | OverrideRefusalService behind leave.OverrideRefusal | leave · core, `leave.OverrideRefusal` | unit | AC-005-06, AC-005-07, AC-005-09 | planned |
| S-04 | in-memory wiring and the acceptance suite | leave · composition | acceptance | AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07, AC-005-08, AC-005-09 | planned |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, `composition` for the wiring.

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The override move first, then the query, then the service and the wiring.

```mermaid
flowchart TD
  S01["S-01 override"] --> S02["S-02 query"]
  S02["S-02 query"] --> S03["S-03 use case"]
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

### S-01 LeaveRequest.override and Override

**Why:** RULE-005 belongs to the request.

**Where it sits:** leave · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Add `override(by, role, reason, needsApproval, approver)` making an `Override`.
2. Test the two moves, the short reasons and the states that refuse.

**Test level:** unit: the core calls nothing, so a plain unit test with a fixed clock proves it fast

**Check it:** AC-005-02, AC-005-03, AC-005-04, AC-005-05. Run the `LeaveRequest` tests.

**You should see:** `Pending` or `Approved` after an override; every refusal leaves `RuleRefused`.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-005): override a rule refusal with a reason

RULE-005 in the request.

Refs: UC-005, AC-005-02, AC-005-03, AC-005-04, AC-005-05
```

**Next:** S-02, Refused requests query.
### S-02 Refused requests query

**Why:** HR needs the list before choosing.

**Where it sits:** leave · port `leave.LeaveRequests` (add `refused`). It reaches another hexagon only through a declared port.

**What we do:**

1. Add `refused(employee)` to the port, its fake and its contract suite.

**Test level:** contract: one suite written against the port and run here against its fake; the real adapter will run the same suite later

**Check it:** AC-005-01. Run the contract suite.

**You should see:** only `RuleRefused` requests, newest first.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-005): list requests the rules refused

HR's list.

Refs: UC-005, AC-005-01
```

**Next:** S-03, OverrideRefusalService on the fakes.
### S-03 OverrideRefusalService on the fakes

**Why:** The service after its ports.

**Where it sits:** leave · core behind driving port `leave.OverrideRefusal`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the port.
2. Write the service: access (HR clerk or administrator, never own: AC-005-06, AC-005-09), lock, find, approver, override, save, log with the reason (AC-005-07).

**Test level:** unit: core, unit tests on fakes

**Check it:** AC-005-06, AC-005-07, AC-005-09. Run the service tests.

**You should see:** a manager, the employee and the clerk on her own request are refused.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-005): override through leave.OverrideRefusal

The flow on fakes.

Refs: UC-005, AC-005-06, AC-005-07, AC-005-09
```

**Next:** S-04, Wire it and run every criterion.
### S-04 Wire it and run every criterion

**Why:** The criteria are what HR and the manager see.

**Where it sits:** composition root, in-memory adapters. It reaches another hexagon only through a declared port.

**What we do:**

1. Add the service to the test composition root.
2. Run `UC-005.feature`; AC-005-08's e-mail through the outbox.

**Test level:** acceptance: the criteria are what the employee sees, so they run end to end through the driving port on in-memory adapters

**Check it:** AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07, AC-005-08, AC-005-09. Run the acceptance suite tagged `@AC-005-`.

**You should see:** nine scenarios green.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-005): run every override criterion end to end

Proved with the log and the e-mail.

Refs: UC-005, AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07, AC-005-08, AC-005-09
```

**Next:** the log, then `/vbench:verify` once the plan is built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-005 and its criteria, once a person approves them (today they are draft) |
| D2 Structure | the hexagons named in each step's Hexagon · port column; no new port beyond the [hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its design sequence and design class diagrams |
| D4 Code | S-01, S-02, S-03: behind the driving port, each class naming `Realises UC-005` |
| D5 Unit and integration | S-01, S-02, S-03; integration tests of the real adapters come with the adapter plan once OPEN-013 is decided |
| D6 System | S-04: every criterion run end to end on the in-memory adapters |
| D7 Static | the linter, the type checker and the whole suite, green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-04: every AC-005-NN named by a test |

## Findings and references

None: the research helper needs the web, and no web search was approved for this run. The patterns cited are those
of VBench's pattern library (`plugin/reference/patterns/`), not reopened here.

## Asked

Nobody could be asked in this run; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | The adapters are not chosen (OPEN-013): stop before them and plan on in-memory adapters? | yes; `/vbench:adr` for each, later | assumed, not asked: yes, adapters left to a later plan |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-005 on this plan? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

No entries yet: the plan is proposed.
