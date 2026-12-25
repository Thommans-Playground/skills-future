# Plan: UC-010 Give a leave summary

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-010-give-a-leave-summary`, made once the plan is approved.
**Proves:** every criterion in [UC-010.feature](UC-010.feature)

Read this from top to bottom, one step at a time. The log at the bottom is kept as you go, with the same step IDs.

## What we are building, and why

Another internal system learns an employee's balances and approved leave ahead, without sick leave's category. See [UC-010](README.md), from REQ-009 (FR-013).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-009.
- The use cases it needs are done: UC-001.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds wait for their technology: clock, sign-in, store (OPEN-007). Steps S-01 to S-03 do not wait.
- No service scaffold: UC-001's plan sets it up.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Visibility rules | leave · core | unit | AC-010-03 | planned |
| S-02 | `Identity`, `Clock`, `Balances`, `Requests` fakes and contract suites | leave · Identity, Clock, Balances, Requests | contract | AC-010-01 | planned |
| S-03 | LeaveSummaryService on the fakes | leave · core, `leave.LeaveSummaries` | unit | AC-010-01, AC-010-02, AC-010-03 | planned |
| S-04 | clock, sign-in, store adapters | leave · adapters | integration | AC-010-01 | planned |
| S-05 | summary service and wiring, each criterion end to end | leave · composition | acceptance | AC-010-01, AC-010-02, AC-010-03 | planned |

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 Visibility rules"] --> S02["S-02 `Identity`, `Clock`, `Balanc"]
  S02["S-02 `Identity`, `Clock`, `Balanc"] --> S03["S-03 LeaveSummaryService on the f"]
  S03["S-03 LeaveSummaryService on the f"] --> S04["S-04 clock, sign-in, store adapte"]
  S04["S-04 clock, sign-in, store adapte"] --> S05["S-05 summary service and wiring, "]
```

## Patterns we use

Repository for each aggregate; transactional outbox for e-mail (shared mechanism: telling people); the log written in the same unit of work (shared mechanism: logging).

## Practices we follow

One contract suite for each port; the clock fixed in tests (shared mechanism: the time).

## The steps

### S-01 Visibility rules

**Why:** The rules call nothing, so they come first.

**Where it sits:** leave · core.

**What we do:** The domain behaviour this use case needs: of(viewer, request). Rules: RULE-005.

**Test level:** unit.

**Check it:** AC-010-03.

**You should see:** the tests for AC-010-03 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-010): visibility rules` · `Refs: UC-010, AC-010-03`

**Next:** S-02.

### S-02 `Identity`, `Clock`, `Balances`, `Requests` fakes and contract suites

**Why:** The service needs its outbound ports; a fake and one contract suite per port let the core run without the adapters. Ports already built by an earlier plan are reused, not rebuilt.

**Where it sits:** leave · Identity, Clock, Balances, Requests.

**What we do:** A port interface, an in-memory fake, and a contract suite the real adapter must also pass.

**Test level:** contract.

**Check it:** AC-010-01.

**You should see:** the tests for AC-010-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-010): identity, clock, balances, requests fakes and contract suites` · `Refs: UC-010, AC-010-01`

**Next:** S-03.

### S-03 LeaveSummaryService on the fakes

**Why:** The use case's logic, tested fast against the fakes.

**Where it sits:** leave · core, `leave.LeaveSummaries`.

**What we do:** `summary(employeeId)`, each meeting its postconditions in the use case's System operations table.

**Test level:** unit.

**Check it:** AC-010-01, AC-010-02, AC-010-03.

**You should see:** the tests for AC-010-01, AC-010-02, AC-010-03 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-010): leavesummaryservice on the fakes` · `Refs: UC-010, AC-010-01`

**Next:** S-04.

### S-04 clock, sign-in, store adapters

**Why:** The real adapters pass the same contract suites.

**Where it sits:** leave · adapters.

**What we do:** Each adapter passes its port's contract suite against the real thing. Technology waits for OPEN-007.

**Test level:** integration.

**Check it:** AC-010-01.

**You should see:** the tests for AC-010-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-010): clock, sign-in, store adapters` · `Refs: UC-010, AC-010-01`

**Next:** S-05.

### S-05 summary service and wiring, each criterion end to end

**Why:** Proves the use case as the actor sees it.

**Where it sits:** leave · composition.

**What we do:** The summary service adapter calls `leave.LeaveSummaries`; each scenario in the feature file runs end to end.

**Test level:** acceptance.

**Check it:** AC-010-01, AC-010-02, AC-010-03.

**You should see:** the tests for AC-010-01, AC-010-02, AC-010-03 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-010): summary service and wiring, each criterion end to end` · `Refs: UC-010, AC-010-01`

**Next:** done: run the whole suite, then `/vbench:tdd` marks the plan done.

## Log

| Date | Step | What happened |
|---|---|---|
