# Plan: UC-002 Decide a leave request

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-002-decide-a-leave-request`, made once the plan is approved.
**Proves:** every criterion in [UC-002.feature](UC-002.feature)

Read this from top to bottom, one step at a time. The log at the bottom is kept as you go, with the same step IDs.

## What we are building, and why

A manager approves or refuses a direct report's pending request, knowing who else is away. See [UC-002](README.md), from REQ-003, REQ-005, REQ-016 (FR-005, FR-009, FR-020, NFR-003).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-003, REQ-005, REQ-016.
- The use cases it needs are done: UC-001.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds wait for their technology: audit module, outbox, people module, sign-in, store (OPEN-007). Steps S-01 to S-03 do not wait.
- No service scaffold: UC-001's plan sets it up.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Visibility, LeaveRequest, LeaveBalance rules | leave · core | unit | AC-002-02, AC-002-06, AC-002-07 | planned |
| S-02 | `Identity`, `Directory`, `Requests`, `Balances`, `AuditLog`, `Notifications` fakes and contract suites | leave · Identity, Directory, Requests, Balances, AuditLog, Notifications | contract | AC-002-01 | planned |
| S-03 | DecideRequestService on the fakes | leave · core, `leave.DecideRequest` | unit | AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07 | planned |
| S-04 | audit module, outbox, people module, sign-in, store adapters | leave · adapters | integration | AC-002-01 | planned |
| S-05 | web and wiring, each criterion end to end | leave · composition | acceptance | AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07 | planned |

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 Visibility, LeaveRequest, Le"] --> S02["S-02 `Identity`, `Directory`, `Re"]
  S02["S-02 `Identity`, `Directory`, `Re"] --> S03["S-03 DecideRequestService on the "]
  S03["S-03 DecideRequestService on the "] --> S04["S-04 audit module, outbox, people"]
  S04["S-04 audit module, outbox, people"] --> S05["S-05 web and wiring, each criteri"]
```

## Patterns we use

Repository for each aggregate; transactional outbox for e-mail (shared mechanism: telling people); the log written in the same unit of work (shared mechanism: logging).

## Practices we follow

One contract suite for each port; the clock fixed in tests (shared mechanism: the time).

## The steps

### S-01 Visibility, LeaveRequest, LeaveBalance rules

**Why:** The rules call nothing, so they come first.

**Where it sits:** leave · core.

**What we do:** The domain behaviour this use case needs: of(viewer, request), decide(by, approve, reason), book(hours). Rules: RULE-003, RULE-005.

**Test level:** unit.

**Check it:** AC-002-02, AC-002-06, AC-002-07.

**You should see:** the tests for AC-002-02, AC-002-06, AC-002-07 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-002): visibility, leaverequest, leavebalance rules` · `Refs: UC-002, AC-002-02`

**Next:** S-02.

### S-02 `Identity`, `Directory`, `Requests`, `Balances`, `AuditLog`, `Notifications` fakes and contract suites

**Why:** The service needs its outbound ports; a fake and one contract suite per port let the core run without the adapters. Ports already built by an earlier plan are reused, not rebuilt.

**Where it sits:** leave · Identity, Directory, Requests, Balances, AuditLog, Notifications.

**What we do:** A port interface, an in-memory fake, and a contract suite the real adapter must also pass.

**Test level:** contract.

**Check it:** AC-002-01.

**You should see:** the tests for AC-002-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-002): identity, directory, requests, balances, auditlog, notifications fakes and contract suites` · `Refs: UC-002, AC-002-01`

**Next:** S-03.

### S-03 DecideRequestService on the fakes

**Why:** The use case's logic, tested fast against the fakes.

**Where it sits:** leave · core, `leave.DecideRequest`.

**What we do:** `pendingForMe()`, `decide(requestId, approve, reason)`, each meeting its postconditions in the use case's System operations table.

**Test level:** unit.

**Check it:** AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07.

**You should see:** the tests for AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-002): deciderequestservice on the fakes` · `Refs: UC-002, AC-002-01`

**Next:** S-04.

### S-04 audit module, outbox, people module, sign-in, store adapters

**Why:** The real adapters pass the same contract suites.

**Where it sits:** leave · adapters.

**What we do:** Each adapter passes its port's contract suite against the real thing. Technology waits for OPEN-007.

**Test level:** integration.

**Check it:** AC-002-01.

**You should see:** the tests for AC-002-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-002): audit module, outbox, people module, sign-in, store adapters` · `Refs: UC-002, AC-002-01`

**Next:** S-05.

### S-05 web and wiring, each criterion end to end

**Why:** Proves the use case as the actor sees it.

**Where it sits:** leave · composition.

**What we do:** The web adapter calls `leave.DecideRequest`; each scenario in the feature file runs end to end.

**Test level:** acceptance.

**Check it:** AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07.

**You should see:** the tests for AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-002): web and wiring, each criterion end to end` · `Refs: UC-002, AC-002-01`

**Next:** done: run the whole suite, then `/vbench:tdd` marks the plan done.

## Log

| Date | Step | What happened |
|---|---|---|
