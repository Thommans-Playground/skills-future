# Plan: UC-005 Override a refusal

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-005-override-a-refusal`, made once the plan is approved.
**Proves:** every criterion in [UC-005.feature](UC-005.feature)

Read this from top to bottom, one step at a time. The log at the bottom is kept as you go, with the same step IDs.

## What we are building, and why

An HR clerk sets aside a rule that wrongly refused a request, with the reason on record. See [UC-005](README.md), from REQ-007, REQ-006 (FR-011, FR-010, NFR-005).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-007, REQ-006.
- The use cases it needs are done: UC-001.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds wait for their technology: audit module, outbox, people module, sign-in, store (OPEN-007). Steps S-01 to S-03 do not wait.
- No service scaffold: UC-001's plan sets it up.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | LeaveRequest, LeaveBalance rules | leave · core | unit | AC-005-02, AC-005-03, AC-005-04, AC-005-06 | planned |
| S-02 | `Identity`, `Requests`, `Directory`, `Balances`, `AuditLog`, `Notifications` fakes and contract suites | leave · Identity, Requests, Directory, Balances, AuditLog, Notifications | contract | AC-005-01 | planned |
| S-03 | OverrideRefusalService on the fakes | leave · core, `leave.OverrideRefusal` | unit | AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06 | planned |
| S-04 | audit module, outbox, people module, sign-in, store adapters | leave · adapters | integration | AC-005-01 | planned |
| S-05 | web and wiring, each criterion end to end | leave · composition | acceptance | AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06 | planned |

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 LeaveRequest, LeaveBalance r"] --> S02["S-02 `Identity`, `Requests`, `Dir"]
  S02["S-02 `Identity`, `Requests`, `Dir"] --> S03["S-03 OverrideRefusalService on th"]
  S03["S-03 OverrideRefusalService on th"] --> S04["S-04 audit module, outbox, people"]
  S04["S-04 audit module, outbox, people"] --> S05["S-05 web and wiring, each criteri"]
```

## Patterns we use

Repository for each aggregate; transactional outbox for e-mail (shared mechanism: telling people); the log written in the same unit of work (shared mechanism: logging).

## Practices we follow

One contract suite for each port; the clock fixed in tests (shared mechanism: the time).

## The steps

### S-01 LeaveRequest, LeaveBalance rules

**Why:** The rules call nothing, so they come first.

**Where it sits:** leave · core.

**What we do:** The domain behaviour this use case needs: override(by, reason, needsApproval), book(hours). Rules: RULE-006.

**Test level:** unit.

**Check it:** AC-005-02, AC-005-03, AC-005-04, AC-005-06.

**You should see:** the tests for AC-005-02, AC-005-03, AC-005-04, AC-005-06 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-005): leaverequest, leavebalance rules` · `Refs: UC-005, AC-005-02`

**Next:** S-02.

### S-02 `Identity`, `Requests`, `Directory`, `Balances`, `AuditLog`, `Notifications` fakes and contract suites

**Why:** The service needs its outbound ports; a fake and one contract suite per port let the core run without the adapters. Ports already built by an earlier plan are reused, not rebuilt.

**Where it sits:** leave · Identity, Requests, Directory, Balances, AuditLog, Notifications.

**What we do:** A port interface, an in-memory fake, and a contract suite the real adapter must also pass.

**Test level:** contract.

**Check it:** AC-005-01.

**You should see:** the tests for AC-005-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-005): identity, requests, directory, balances, auditlog, notifications fakes and contract suites` · `Refs: UC-005, AC-005-01`

**Next:** S-03.

### S-03 OverrideRefusalService on the fakes

**Why:** The use case's logic, tested fast against the fakes.

**Where it sits:** leave · core, `leave.OverrideRefusal`.

**What we do:** `override(requestId, reason)`, each meeting its postconditions in the use case's System operations table.

**Test level:** unit.

**Check it:** AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06.

**You should see:** the tests for AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-005): overriderefusalservice on the fakes` · `Refs: UC-005, AC-005-01`

**Next:** S-04.

### S-04 audit module, outbox, people module, sign-in, store adapters

**Why:** The real adapters pass the same contract suites.

**Where it sits:** leave · adapters.

**What we do:** Each adapter passes its port's contract suite against the real thing. Technology waits for OPEN-007.

**Test level:** integration.

**Check it:** AC-005-01.

**You should see:** the tests for AC-005-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-005): audit module, outbox, people module, sign-in, store adapters` · `Refs: UC-005, AC-005-01`

**Next:** S-05.

### S-05 web and wiring, each criterion end to end

**Why:** Proves the use case as the actor sees it.

**Where it sits:** leave · composition.

**What we do:** The web adapter calls `leave.OverrideRefusal`; each scenario in the feature file runs end to end.

**Test level:** acceptance.

**Check it:** AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06.

**You should see:** the tests for AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-005): web and wiring, each criterion end to end` · `Refs: UC-005, AC-005-01`

**Next:** done: run the whole suite, then `/vbench:tdd` marks the plan done.

## Log

| Date | Step | What happened |
|---|---|---|
