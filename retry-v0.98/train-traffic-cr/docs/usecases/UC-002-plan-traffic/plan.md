# Plan: UC-002 Plan traffic

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-002-plan-traffic` (lower case), made once the plan is approved.
**Proves:** AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09 (from [UC-002.feature](UC-002.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the bottom are kept as you go, with the same step IDs.

## What we are building, and why

Afterwards a traffic planner can make a region's plan for a period, and the system refuses one that puts two trains on one section at once. Routes (UC-003) then follow it. See [the use case](README.md); it cites REQ-003, FR-001, FR-002, NFR-009.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-003, FR-001, FR-002, NFR-009. **Not yet:** they are draft, and so is UC-002; this plan waits for both approvals.
- The use cases it needs are done, from its `needs:` line: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: `api/routing`, `store/postgres` and `railway/client` are chosen on the hexagons page; the identity provider behind sign-in is not (Choices still open).
- The service `routing-service` does not exist yet: scaffold it with `/vbench:service` (Python, FastAPI, the stack default) before S-01. It brings a Postgres, a container image, health checks and metrics; this slice needs the Postgres and the health check now, and leaves the metrics dashboards for later (assumed: the recommendation for a project with no type set).

**Dropped or reused before writing steps:** no plan editing after it is active (out for now, in the use case's Asked table).

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | TrafficPlan, PlannedPath and the conflict rule | routing · core | unit | AC-002-02, AC-002-05, AC-002-06 | planned |
| S-02 | routing.Plans and routing.Network, with fakes | routing · `routing.Plans`, `routing.Network` | contract | AC-002-04, AC-002-07 | planned |
| S-03 | PlanTrafficService on the fakes | routing · core, `routing.PlanTraffic` | unit | AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-09 | planned |
| S-04 | store/postgres and railway/client | routing · `adapters/outbound/store_postgres`, `adapters/outbound/railway_client` | integration | AC-002-04, AC-002-07 | planned |
| S-05 | api/routing for plans | routing · `adapters/inbound/api_routing` | integration | AC-002-03 | planned |
| S-06 | the wiring, the time probe and each criterion end to end | routing · composition | acceptance | AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09 | planned |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 plan and conflicts"]
  S02["S-02 driven ports"]
  S03["S-03 use case on fakes"]
  S04["S-04 real adapters"]
  S05["S-05 web adapter"]
  S06["S-06 wiring and acceptance"]
  S01 --> S02
  S02 --> S03
  S03 --> S04
  S04 --> S05
  S05 --> S06
```

## Patterns we use

No pattern is needed beyond the hexagon itself: one aggregate, one transaction, no event.

## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, safety rules (RULE-001) whose reasons live only in someone's head; a comment that restates the code hides the reason when the rule is later changed.
**Where it applies:** S-01, S-03
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (as recorded in VBench's practices library; not opened again here, web access was off). Quote: "Why certain design or implementation decisions were adopted, especially in cases where the decision may seem counter-intuitive."
**Trade-off:** a little more writing for each rule, which is cheap next to a rule changed without knowing why.

## The steps

### S-01 TrafficPlan, PlannedPath and the conflict rule

**Why:** The conflict rule (RULE-001) is the plan's reason to exist.

**Where it sits:** routing · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `TrafficPlan` with its paths, period and status.
2. Write `submit(otherActive)`: refuse on overlap, or on another active plan.
3. Write `endIfOver(now)`.

**Test level:** unit: the core calls nothing, so plain unit tests prove its rules fast and alone

**Check it:** AC-002-02, AC-002-05, AC-002-06: the outline rows and the end of period pass

**You should see:** green; 07:20 to 07:40 after 07:00 to 07:20 is no conflict

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-002): add TrafficPlan and its conflict rule

The conflict rule (RULE-001) is the plan's reason to exist.

Refs: UC-002, AC-002-02, AC-002-05, AC-002-06
```

**Next:** S-02, routing.Plans and routing.Network, with fakes

### S-02 routing.Plans and routing.Network, with fakes

**Why:** The use case calls them.

**Where it sits:** routing · ports `routing.Plans`, `routing.Network` (call). It reaches another hexagon only through a declared port.

**What we do:**

1. Declare both ports; write fakes and contract suites (a saved plan is found; a stale version is refused; sections of a region are listed).

**Test level:** contract: one suite states what the port promises; it runs here against the fake adapter and later against the real one

**Check it:** AC-002-04, AC-002-07: the suites pass on the fakes

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-002): add routing.Plans and routing.Network with fakes

The use case calls them.

Refs: UC-002, AC-002-04, AC-002-07
```

**Next:** S-03, PlanTrafficService on the fakes

### S-03 PlanTrafficService on the fakes

**Why:** Every flow and extension, without a database.

**Where it sits:** routing · core, driving port `routing.PlanTraffic`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the five operations of the design class diagram.
2. Check the region with the `mayAct` policy (mechanism: who may do what).

**Test level:** unit: the use case runs on the fakes, so every flow and extension is proved without a database or broker

**Check it:** AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-09: each criterion as a unit test

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-002): add PlanTrafficService

Every flow and extension, without a database.

Refs: UC-002, AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-09
```

**Next:** S-04, store/postgres and railway/client

### S-04 store/postgres and railway/client

**Why:** Chosen technology.

**Where it sits:** routing · adapters `store/postgres`, `railway/client`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the tables from the data page.
2. Run S-02's suites against the real adapters.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-002-04, AC-002-07: the suites pass

**You should see:** green against Postgres

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-002): add routing Postgres and railway client adapters

Chosen technology.

Refs: UC-002, AC-002-04, AC-002-07
```

**Next:** S-05, api/routing for plans

### S-05 api/routing for plans

**Why:** The console reaches the use case through it.

**Where it sits:** routing · adapter `api/routing`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the plan routes of the API page; map `Refused` to `plan.conflict` and `auth.forbidden`.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-002-03: a refused submit returns 409 with the message

**You should see:** 409 and the conflict named

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-002): add the plans API

The console reaches the use case through it.

Refs: UC-002, AC-002-03
```

**Next:** S-06, the wiring, the time probe and each criterion end to end

### S-06 the wiring, the time probe and each criterion end to end

**Why:** Last, the parts are joined.

**Where it sits:** routing · composition root. It reaches another hexagon only through a declared port.

**What we do:**

1. Wire the service.
2. Run UC-002.feature; AC-002-08 with a probe timing the submit against its 1 s.

**Test level:** acceptance: each criterion runs end to end through the wired service, as the .feature says

**Check it:** AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09: every scenario passes

**You should see:** the whole feature green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-002): wire plan traffic and run UC-002 end to end

Last, the parts are joined.

Refs: UC-002, AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09
```

**Next:** the log, then `/vbench:verify` once tdd has built every step.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-002 and its criteria approved by a person (not yet: draft) |
| D2 Structure | routing; no new port |
| D3 Design | the Design section and diagrams of [UC-002](README.md) |
| D4 Code | S-03: `PlanTrafficService` behind `routing.PlanTraffic` |
| D5 Unit and integration | S-01 to S-05 |
| D6 System | S-06 |
| D7 Static | lint and type checks clean, and the whole suite green, before the last commit |
| D8 Trace | `check.py` Broken 0 and `coverage.py`: every AC above named by a test |

## Findings and references

None yet: the research helper was not run, because web access was off for this run. Offer it again before the build.

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Gate 2: run /vbench:review-usecase UC-002 on this plan? | yes | assumed: no (no one to answer; offered, not run) |
| 2026-12-26 | Approve this plan? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve this plan? | yes | yes (the user, 2026-12-26: "approve all when it's done") |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- No entry yet.
