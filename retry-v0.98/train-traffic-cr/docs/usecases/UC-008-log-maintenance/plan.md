# Plan: UC-008 Log maintenance

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-008-log-maintenance` (lower case), made once the plan is approved.
**Proves:** AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06 (from [UC-008.feature](UC-008.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the bottom are kept as you go, with the same step IDs.

## What we are building, and why

Afterwards a maintenance engineer records each job for good, and anyone allowed reads a train's history, whole or for one onboard system. See [the use case](README.md); it cites REQ-008, REQ-002, FR-021, FR-022.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-008, REQ-002, FR-021, FR-022. **Not yet:** they are draft, and so is UC-008; this plan waits for both approvals.
- The use cases it needs are done, from its `needs:` line: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: `api/health`, `store/postgres` and `railway/client` are all chosen on the hexagons page.
- The service `health-service` is scaffolded by UC-006's plan; this plan adds to it.

**Dropped or reused before writing steps:** no edit or delete of a record: a correction is a new record (RULE-015).

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | MaintenanceRecord | train-health · core | unit | AC-008-03, AC-008-06 | planned |
| S-02 | health.Store for records, with its fake | train-health · `health.Store`, `health.Network` | contract | AC-008-02, AC-008-04 | planned |
| S-03 | LogMaintenanceService on the fakes | train-health · core, `health.Maintenance` | unit | AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06 | planned |
| S-04 | store/postgres and api/health for maintenance | train-health · `adapters/outbound/store_postgres`, `adapters/inbound/api_health` | integration | AC-008-02, AC-008-04, AC-008-05 | planned |
| S-05 | the screen, the wiring and each criterion end to end | train-health · composition | acceptance | AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06 | planned |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 record"]
  S02["S-02 store"]
  S03["S-03 use case on fakes"]
  S04["S-04 real adapters"]
  S05["S-05 wiring and acceptance"]
  S01 --> S02
  S02 --> S03
  S03 --> S04
  S04 --> S05
```

## Patterns we use

No pattern is needed: one aggregate, written once.

## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, safety rules (RULE-015) whose reasons live only in someone's head; a comment that restates the code hides the reason when the rule is later changed.
**Where it applies:** S-01
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (as recorded in VBench's practices library; not opened again here, web access was off). Quote: "Why certain design or implementation decisions were adopted, especially in cases where the decision may seem counter-intuitive."
**Trade-off:** a little more writing for each rule, which is cheap next to a rule changed without knowing why.

## The steps

### S-01 MaintenanceRecord

**Why:** RULE-015 calls nothing.

**Where it sits:** train-health · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `MaintenanceRecord.record` with field checks; no change operation.

**Test level:** unit: the core calls nothing, so plain unit tests prove its rules fast and alone

**Check it:** AC-008-03, AC-008-06: the outline rows pass

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): add MaintenanceRecord

RULE-015 calls nothing.

Refs: UC-008, AC-008-03, AC-008-06
```

**Next:** S-02, health.Store for records, with its fake

### S-02 health.Store for records, with its fake

**Why:** The use case adds and lists records.

**Where it sits:** train-health · ports. It reaches another hexagon only through a declared port.

**What we do:**

1. Extend the store suite: add, history newest first, filter by system.

**Test level:** contract: one suite states what the port promises; it runs here against the fake adapter and later against the real one

**Check it:** AC-008-02, AC-008-04: the suites pass

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): extend the health store for maintenance

The use case adds and lists records.

Refs: UC-008, AC-008-02, AC-008-04
```

**Next:** S-03, LogMaintenanceService on the fakes

### S-03 LogMaintenanceService on the fakes

**Why:** Every flow without real systems.

**Where it sits:** train-health · core, driving port. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the two operations.

**Test level:** unit: the use case runs on the fakes, so every flow and extension is proved without a database or broker

**Check it:** AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06: each criterion as a unit test

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): add LogMaintenanceService

Every flow without real systems.

Refs: UC-008, AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06
```

**Next:** S-04, store/postgres and api/health for maintenance

### S-04 store/postgres and api/health for maintenance

**Why:** Chosen technology; the table refuses updates (an append-only grant).

**Where it sits:** train-health · adapters. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the table and routes; run S-02's suites.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-008-02, AC-008-04, AC-008-05: the suites pass

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): add maintenance storage and API

Chosen technology; the table refuses updates (an append-only grant).

Refs: UC-008, AC-008-02, AC-008-04, AC-008-05
```

**Next:** S-05, the screen, the wiring and each criterion end to end

### S-05 the screen, the wiring and each criterion end to end

**Why:** Last, the parts are joined.

**Where it sits:** train-health · composition root and the `console`. It reaches another hexagon only through a declared port.

**What we do:**

1. Build the maintenance form and history in the console, following the Screens part of `plugin/reference/standards.md`: each field's message beside it.
2. Run UC-008.feature.

**Test level:** acceptance: each criterion runs end to end through the wired service, as the .feature says

**Check it:** AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06: every scenario passes

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): run UC-008 end to end

Last, the parts are joined.

Refs: UC-008, AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06
```

**Next:** the log, then `/vbench:verify` once tdd has built every step.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-008 and its criteria approved by a person (not yet: draft) |
| D2 Structure | train-health; no new port |
| D3 Design | the Design section and diagrams of [UC-008](README.md) |
| D4 Code | S-03: `LogMaintenanceService` |
| D5 Unit and integration | S-01 to S-04 |
| D6 System | S-05 |
| D7 Static | lint and type checks clean, and the whole suite green, before the last commit |
| D8 Trace | `check.py` Broken 0 and `coverage.py`: every AC above named by a test |

## Findings and references

None yet: the research helper was not run, because web access was off for this run. Offer it again before the build.

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Gate 2: run /vbench:review-usecase UC-008 on this plan? | yes | assumed: no (no one to answer; offered, not run) |
| 2026-12-26 | Approve this plan? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve this plan? | yes | yes (the user, 2026-12-26: "approve all when it's done") |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- No entry yet.
