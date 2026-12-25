# Plan: UC-001 Request leave

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-001-request-leave`, made once the plan is approved.
**Proves:** every criterion in [UC-001.feature](UC-001.feature)

Read this from top to bottom, one step at a time. The log at the bottom is kept as you go, with the same step IDs.

## What we are building, and why

An employee asks for leave and learns at once whether the rules allow it, and whether their manager must approve. See [UC-001](README.md), from REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-015 (FR-001, FR-002, FR-003, FR-004, FR-007, FR-008, FR-009, FR-010, FR-019, NFR-001, NFR-002).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-015.
- The use cases it needs are done: UC-007, UC-008, UC-009.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds wait for their technology: audit module, clock, outbox, people module, sign-in, store (OPEN-007). Steps S-01 to S-03 do not wait.
- Set up the service scaffold inside the portal extension (NFR-004) as the first commit.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | RuleCheck, LeaveRequest, LeaveBalance rules | leave · core | unit | AC-001-03, AC-001-04, AC-001-06 | planned |
| S-02 | `Identity`, `Directory`, `Rules`, `Balances`, `Clock`, `Requests`, `AuditLog`, `Notifications` fakes and contract suites | leave · Identity, Directory, Rules, Balances, Clock, Requests, AuditLog, Notifications | contract | AC-001-01 | planned |
| S-03 | RequestLeaveService on the fakes | leave · core, `leave.RequestLeave` | unit | AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10 | planned |
| S-04 | audit module, clock, outbox, people module, sign-in, store adapters | leave · adapters | integration | AC-001-01 | planned |
| S-05 | web and wiring, each criterion end to end | leave · composition | acceptance | AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10 | planned |

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 RuleCheck, LeaveRequest, Lea"] --> S02["S-02 `Identity`, `Directory`, `Ru"]
  S02["S-02 `Identity`, `Directory`, `Ru"] --> S03["S-03 RequestLeaveService on the f"]
  S03["S-03 RequestLeaveService on the f"] --> S04["S-04 audit module, clock, outbox,"]
  S04["S-04 audit module, clock, outbox,"] --> S05["S-05 web and wiring, each criteri"]
```

## Patterns we use

Repository for each aggregate; transactional outbox for e-mail (shared mechanism: telling people); the log written in the same unit of work (shared mechanism: logging).

## Practices we follow

One contract suite for each port; the clock fixed in tests (shared mechanism: the time).

## The steps

### S-01 RuleCheck, LeaveRequest, LeaveBalance rules

**Why:** The rules call nothing, so they come first.

**Where it sits:** leave · core.

**What we do:** The domain behaviour this use case needs: check(request, balance, rules), check(request, balance, rules), submit(verdict, needsApproval), book(hours). Rules: RULE-001, RULE-002.

**Test level:** unit.

**Check it:** AC-001-03, AC-001-04, AC-001-06.

**You should see:** the tests for AC-001-03, AC-001-04, AC-001-06 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-001): rulecheck, leaverequest, leavebalance rules` · `Refs: UC-001, AC-001-03`

**Next:** S-02.

### S-02 `Identity`, `Directory`, `Rules`, `Balances`, `Clock`, `Requests`, `AuditLog`, `Notifications` fakes and contract suites

**Why:** The service needs its outbound ports; a fake and one contract suite per port let the core run without the adapters.

**Where it sits:** leave · Identity, Directory, Rules, Balances, Clock, Requests, AuditLog, Notifications.

**What we do:** A port interface, an in-memory fake, and a contract suite the real adapter must also pass.

**Test level:** contract.

**Check it:** AC-001-01.

**You should see:** the tests for AC-001-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-001): identity, directory, rules, balances, clock, requests, auditlog, notifications fakes and contract suites` · `Refs: UC-001, AC-001-01`

**Next:** S-03.

### S-03 RequestLeaveService on the fakes

**Why:** The use case's logic, tested fast against the fakes.

**Where it sits:** leave · core, `leave.RequestLeave`.

**What we do:** `preview(category, dates)`, `submit(category, dates)`, each meeting its postconditions in the use case's System operations table.

**Test level:** unit.

**Check it:** AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10.

**You should see:** the tests for AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-001): requestleaveservice on the fakes` · `Refs: UC-001, AC-001-01`

**Next:** S-04.

### S-04 audit module, clock, outbox, people module, sign-in, store adapters

**Why:** The real adapters pass the same contract suites.

**Where it sits:** leave · adapters.

**What we do:** Each adapter passes its port's contract suite against the real thing. Technology waits for OPEN-007.

**Test level:** integration.

**Check it:** AC-001-01.

**You should see:** the tests for AC-001-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-001): audit module, clock, outbox, people module, sign-in, store adapters` · `Refs: UC-001, AC-001-01`

**Next:** S-05.

### S-05 web and wiring, each criterion end to end

**Why:** Proves the use case as the actor sees it.

**Where it sits:** leave · composition.

**What we do:** The web adapter calls `leave.RequestLeave`; each scenario in the feature file runs end to end.

**Test level:** acceptance.

**Check it:** AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10.

**You should see:** the tests for AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-001): web and wiring, each criterion end to end` · `Refs: UC-001, AC-001-01`

**Next:** done: run the whole suite, then `/vbench:tdd` marks the plan done.

## Log

| Date | Step | What happened |
|---|---|---|
