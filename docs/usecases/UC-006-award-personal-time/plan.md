# Plan: UC-006 Award personal time

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-006-award-personal-time`, made once the plan is approved.
**Proves:** every criterion in [UC-006.feature](UC-006.feature)

Read this from top to bottom, one step at a time. The log at the bottom is kept as you go, with the same step IDs.

## What we are building, and why

A manager gives a direct report extra personal time, within their limit. See [UC-006](README.md), from REQ-008 (FR-012).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-008.
- The use cases it needs are done: UC-008, UC-009.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds wait for their technology: audit module, clock, people module, sign-in, store (OPEN-007). Steps S-01 to S-03 do not wait.
- No service scaffold: UC-001's plan sets it up.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | LeaveBalance rules | leave · core | unit | AC-006-02, AC-006-03 | planned |
| S-02 | `Identity`, `Directory`, `Clock`, `Balances`, `AuditLog` fakes and contract suites | leave · Identity, Directory, Clock, Balances, AuditLog | contract | AC-006-01 | planned |
| S-03 | AwardTimeService on the fakes | leave · core, `leave.AwardTime` | unit | AC-006-01, AC-006-02, AC-006-03 | planned |
| S-04 | audit module, clock, people module, sign-in, store adapters | leave · adapters | integration | AC-006-01 | planned |
| S-05 | web and wiring, each criterion end to end | leave · composition | acceptance | AC-006-01, AC-006-02, AC-006-03 | planned |

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 LeaveBalance rules"] --> S02["S-02 `Identity`, `Directory`, `Cl"]
  S02["S-02 `Identity`, `Directory`, `Cl"] --> S03["S-03 AwardTimeService on the fake"]
  S03["S-03 AwardTimeService on the fake"] --> S04["S-04 audit module, clock, people "]
  S04["S-04 audit module, clock, people "] --> S05["S-05 web and wiring, each criteri"]
```

## Patterns we use

Repository for each aggregate; transactional outbox for e-mail (shared mechanism: telling people); the log written in the same unit of work (shared mechanism: logging).

## Practices we follow

One contract suite for each port; the clock fixed in tests (shared mechanism: the time).

## The steps

### S-01 LeaveBalance rules

**Why:** The rules call nothing, so they come first.

**Where it sits:** leave · core.

**What we do:** The domain behaviour this use case needs: award(by, hours, limit). Rules: RULE-004.

**Test level:** unit.

**Check it:** AC-006-02, AC-006-03.

**You should see:** the tests for AC-006-02, AC-006-03 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-006): leavebalance rules` · `Refs: UC-006, AC-006-02`

**Next:** S-02.

### S-02 `Identity`, `Directory`, `Clock`, `Balances`, `AuditLog` fakes and contract suites

**Why:** The service needs its outbound ports; a fake and one contract suite per port let the core run without the adapters. Ports already built by an earlier plan are reused, not rebuilt.

**Where it sits:** leave · Identity, Directory, Clock, Balances, AuditLog.

**What we do:** A port interface, an in-memory fake, and a contract suite the real adapter must also pass.

**Test level:** contract.

**Check it:** AC-006-01.

**You should see:** the tests for AC-006-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-006): identity, directory, clock, balances, auditlog fakes and contract suites` · `Refs: UC-006, AC-006-01`

**Next:** S-03.

### S-03 AwardTimeService on the fakes

**Why:** The use case's logic, tested fast against the fakes.

**Where it sits:** leave · core, `leave.AwardTime`.

**What we do:** `award(employeeId, hours, reason)`, each meeting its postconditions in the use case's System operations table.

**Test level:** unit.

**Check it:** AC-006-01, AC-006-02, AC-006-03.

**You should see:** the tests for AC-006-01, AC-006-02, AC-006-03 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-006): awardtimeservice on the fakes` · `Refs: UC-006, AC-006-01`

**Next:** S-04.

### S-04 audit module, clock, people module, sign-in, store adapters

**Why:** The real adapters pass the same contract suites.

**Where it sits:** leave · adapters.

**What we do:** Each adapter passes its port's contract suite against the real thing. Technology waits for OPEN-007.

**Test level:** integration.

**Check it:** AC-006-01.

**You should see:** the tests for AC-006-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-006): audit module, clock, people module, sign-in, store adapters` · `Refs: UC-006, AC-006-01`

**Next:** S-05.

### S-05 web and wiring, each criterion end to end

**Why:** Proves the use case as the actor sees it.

**Where it sits:** leave · composition.

**What we do:** The web adapter calls `leave.AwardTime`; each scenario in the feature file runs end to end.

**Test level:** acceptance.

**Check it:** AC-006-01, AC-006-02, AC-006-03.

**You should see:** the tests for AC-006-01, AC-006-02, AC-006-03 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-006): web and wiring, each criterion end to end` · `Refs: UC-006, AC-006-01`

**Next:** done: run the whole suite, then `/vbench:tdd` marks the plan done.

## Log

| Date | Step | What happened |
|---|---|---|
