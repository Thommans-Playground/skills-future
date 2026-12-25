# Plan: UC-009 Keep employees in step with HR

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-009-keep-employees-in-step-with-hr`, made once the plan is approved.
**Proves:** every criterion in [UC-009.feature](UC-009.feature)

Read this from top to bottom, one step at a time. The log at the bottom is kept as you go, with the same step IDs.

## What we are building, and why

Each employee's details, site and manager match HR's systems. See [UC-009](README.md), from REQ-010 (FR-014).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-010.
- The use cases it needs are done: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds wait for their technology: HR feed, audit module, outbox, store (OPEN-007). Steps S-01 to S-03 do not wait.
- No service scaffold: UC-001's plan sets it up.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Employee, LeaveRequest rules | leave · core | unit | AC-009-01 | planned |
| S-02 | `EmployeeFeed`, `Requests`, `AuditLog`, `Notifications` fakes and contract suites | leave · EmployeeFeed, Requests, AuditLog, Notifications | contract | AC-009-01 | planned |
| S-03 | SyncEmployeesService on the fakes | leave · core, `people.Employees` | unit | AC-009-01, AC-009-02, AC-009-03, AC-009-04 | planned |
| S-04 | HR feed, audit module, outbox, store adapters | leave · adapters | integration | AC-009-01 | planned |
| S-05 | HR feed and wiring, each criterion end to end | leave · composition | acceptance | AC-009-01, AC-009-02, AC-009-03, AC-009-04 | planned |

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 Employee, LeaveRequest rules"] --> S02["S-02 `EmployeeFeed`, `Requests`, "]
  S02["S-02 `EmployeeFeed`, `Requests`, "] --> S03["S-03 SyncEmployeesService on the "]
  S03["S-03 SyncEmployeesService on the "] --> S04["S-04 HR feed, audit module, outbo"]
  S04["S-04 HR feed, audit module, outbo"] --> S05["S-05 HR feed and wiring, each cri"]
```

## Patterns we use

Repository for each aggregate; transactional outbox for e-mail (shared mechanism: telling people); the log written in the same unit of work (shared mechanism: logging).

## Practices we follow

One contract suite for each port; the clock fixed in tests (shared mechanism: the time).

## The steps

### S-01 Employee, LeaveRequest rules

**Why:** The rules call nothing, so they come first.

**Where it sits:** leave · core.

**What we do:** The domain behaviour this use case needs: applyChange(change), withdraw(by). Rules: none new.

**Test level:** unit.

**Check it:** AC-009-01.

**You should see:** the tests for AC-009-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-009): employee, leaverequest rules` · `Refs: UC-009, AC-009-01`

**Next:** S-02.

### S-02 `EmployeeFeed`, `Requests`, `AuditLog`, `Notifications` fakes and contract suites

**Why:** The service needs its outbound ports; a fake and one contract suite per port let the core run without the adapters. Ports already built by an earlier plan are reused, not rebuilt.

**Where it sits:** leave · EmployeeFeed, Requests, AuditLog, Notifications.

**What we do:** A port interface, an in-memory fake, and a contract suite the real adapter must also pass.

**Test level:** contract.

**Check it:** AC-009-01.

**You should see:** the tests for AC-009-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-009): employeefeed, requests, auditlog, notifications fakes and contract suites` · `Refs: UC-009, AC-009-01`

**Next:** S-03.

### S-03 SyncEmployeesService on the fakes

**Why:** The use case's logic, tested fast against the fakes.

**Where it sits:** leave · core, `people.Employees`.

**What we do:** `sync(changes)`, each meeting its postconditions in the use case's System operations table.

**Test level:** unit.

**Check it:** AC-009-01, AC-009-02, AC-009-03, AC-009-04.

**You should see:** the tests for AC-009-01, AC-009-02, AC-009-03, AC-009-04 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-009): syncemployeesservice on the fakes` · `Refs: UC-009, AC-009-01`

**Next:** S-04.

### S-04 HR feed, audit module, outbox, store adapters

**Why:** The real adapters pass the same contract suites.

**Where it sits:** leave · adapters.

**What we do:** Each adapter passes its port's contract suite against the real thing. Technology waits for OPEN-007.

**Test level:** integration.

**Check it:** AC-009-01.

**You should see:** the tests for AC-009-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-009): hr feed, audit module, outbox, store adapters` · `Refs: UC-009, AC-009-01`

**Next:** S-05.

### S-05 HR feed and wiring, each criterion end to end

**Why:** Proves the use case as the actor sees it.

**Where it sits:** leave · composition.

**What we do:** The HR feed adapter calls `people.Employees`; each scenario in the feature file runs end to end.

**Test level:** acceptance.

**Check it:** AC-009-01, AC-009-02, AC-009-03, AC-009-04.

**You should see:** the tests for AC-009-01, AC-009-02, AC-009-03, AC-009-04 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-009): hr feed and wiring, each criterion end to end` · `Refs: UC-009, AC-009-01`

**Next:** done: run the whole suite, then `/vbench:tdd` marks the plan done.

## Log

| Date | Step | What happened |
|---|---|---|
