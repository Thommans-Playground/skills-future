# Plan: UC-006 Monitor train systems

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-006-monitor-train-systems` (lower case), made once the plan is approved.
**Proves:** AC-006-01, AC-006-02, AC-006-03, AC-006-04, AC-006-05, AC-006-06 (from [UC-006.feature](UC-006.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the bottom are kept as you go, with the same step IDs.

## What we are building, and why

Afterwards each onboard reading is kept and judged against its normal range, and the dispatcher sees a train's onboard state. See [the use case](README.md); it cites REQ-002, REQ-004, FR-016, FR-017, FR-018.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-002, REQ-004, FR-016, FR-017, FR-018. **Not yet:** they are draft, and so is UC-006; this plan waits for both approvals.
- The use cases it needs are done, from its `needs:` line: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: `api/health`, `store/postgres` and `railway/client` are chosen; `feeds/onboard` and `events/broker` are not (Choices still open).
- The service `health-service` does not exist yet: scaffold it with `/vbench:service` (Python, FastAPI, the stack default) before S-01. It brings a Postgres, a container image, health checks and metrics; this slice needs the Postgres and the health check now, and leaves the metrics dashboards for later (assumed: the recommendation for a project with no type set).

**Dropped or reused before writing steps:** no charts of readings over time: the latest reading per system first.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | NormalRange and OnboardReading | train-health · core | unit | AC-006-02 | planned |
| S-02 | health.Store, health.Network and health.Events, with fakes | train-health · `health.Store`, `health.Network`, `health.Events` | contract | AC-006-04, AC-006-05 | planned |
| S-03 | MonitorOnboardService on the fakes | train-health · core, `health.ReceiveOnboardReadings`, `health.Onboard` | unit | AC-006-01, AC-006-02, AC-006-03, AC-006-04, AC-006-05, AC-006-06 | planned |
| S-04 | store/postgres, railway/client and api/health | train-health · `adapters/outbound/store_postgres`, `adapters/outbound/railway_client`, `adapters/inbound/api_health` | integration | AC-006-03, AC-006-05, AC-006-06 | planned |
| S-05 | feeds/onboard and events/broker | train-health · `adapters/inbound/feeds_onboard`, `adapters/outbound/events_broker` | integration | AC-006-01, AC-006-02 | blocked |
| S-06 | the wiring and each criterion end to end | train-health · composition | acceptance | AC-006-01, AC-006-02, AC-006-03, AC-006-04, AC-006-05, AC-006-06 | planned |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 range rule"]
  S02["S-02 driven ports"]
  S03["S-03 use case on fakes"]
  S04["S-04 real adapters"]
  S05["S-05 real feed"]
  S06["S-06 wiring and acceptance"]
  S01 --> S02
  S02 --> S03
  S03 --> S04
  S04 --> S05
  S05 --> S06
```

## Patterns we use

### Transactional Outbox

**Pattern:** Transactional Outbox
**Problem:** an out-of-range reading is saved and then announced; if the announcement is lost after the save, dispatchers never hear of it.
**Candidates:** publish straight after the save (plain code): loses the event if the process dies between the two; a distributed transaction: the broker is not chosen and may not take part in one.
**Chosen:** an outbox table written in the same transaction as the change, sent by a relay, because it needs nothing from the broker but at-least-once delivery.
**Look out for:** consumers must drop repeats (Idempotent Consumer); the relay's delay counts against the time budget.

```mermaid
flowchart LR
  Service --> Tx["one transaction: change + outbox row"]
  Tx --> Relay
  Relay --> Broker["events/broker (not chosen)"]
```


## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, safety rules (RULE-013) whose reasons live only in someone's head; a comment that restates the code hides the reason when the rule is later changed.
**Where it applies:** S-01, S-03
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (as recorded in VBench's practices library; not opened again here, web access was off). Quote: "Why certain design or implementation decisions were adopted, especially in cases where the decision may seem counter-intuitive."
**Trade-off:** a little more writing for each rule, which is cheap next to a rule changed without knowing why.

## The steps

### S-01 NormalRange and OnboardReading

**Why:** RULE-013 calls nothing.

**Where it sits:** train-health · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `NormalRange.contains`, bounds included.

**Test level:** unit: the core calls nothing, so plain unit tests prove its rules fast and alone

**Check it:** AC-006-02: the outline rows pass

**You should see:** green; 4.5 is in, 4.4 out

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-006): add the normal range rule

RULE-013 calls nothing.

Refs: UC-006, AC-006-02
```

**Next:** S-02, health.Store, health.Network and health.Events, with fakes

### S-02 health.Store, health.Network and health.Events, with fakes

**Why:** The use case calls them.

**Where it sits:** train-health · ports. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the ports, fakes and suites; a reading kept twice is kept once.

**Test level:** contract: one suite states what the port promises; it runs here against the fake adapter and later against the real one

**Check it:** AC-006-04, AC-006-05: the suites pass

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-006): add health ports and fakes

The use case calls them.

Refs: UC-006, AC-006-04, AC-006-05
```

**Next:** S-03, MonitorOnboardService on the fakes

### S-03 MonitorOnboardService on the fakes

**Why:** Every flow without real systems.

**Where it sits:** train-health · core, driving ports. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the two operations.

**Test level:** unit: the use case runs on the fakes, so every flow and extension is proved without a database or broker

**Check it:** AC-006-01, AC-006-02, AC-006-03, AC-006-04, AC-006-05, AC-006-06: each criterion as a unit test

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-006): add MonitorOnboardService

Every flow without real systems.

Refs: UC-006, AC-006-01, AC-006-02, AC-006-03, AC-006-04, AC-006-05, AC-006-06
```

**Next:** S-04, store/postgres, railway/client and api/health

### S-04 store/postgres, railway/client and api/health

**Why:** Chosen technology; readings are inserted in batches (2000 a second, load page).

**Where it sits:** train-health · adapters. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the adapters; run S-02's suites.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-006-03, AC-006-05, AC-006-06: the suites pass

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-006): add health adapters

Chosen technology; readings are inserted in batches (2000 a second, load page).

Refs: UC-006, AC-006-03, AC-006-05, AC-006-06
```

**Next:** S-05, feeds/onboard and events/broker

### S-05 feeds/onboard and events/broker

**Why:** Real readings arrive.

**Where it sits:** train-health · adapters. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the feed for the chosen format; the broker adapter.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-006-01, AC-006-02: a real reading is kept and judged

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-006): add the onboard feed

Real readings arrive.

Refs: UC-006, AC-006-01, AC-006-02
```

**Next:** S-06, the wiring and each criterion end to end

### S-06 the wiring and each criterion end to end

**Why:** Last, the parts are joined.

**Where it sits:** train-health · composition root. It reaches another hexagon only through a declared port.

**What we do:**

1. Wire the service; run UC-006.feature.

**Test level:** acceptance: each criterion runs end to end through the wired service, as the .feature says

**Check it:** AC-006-01, AC-006-02, AC-006-03, AC-006-04, AC-006-05, AC-006-06: every scenario passes

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-006): wire health-service and run UC-006 end to end

Last, the parts are joined.

Refs: UC-006, AC-006-01, AC-006-02, AC-006-03, AC-006-04, AC-006-05, AC-006-06
```

**Next:** the log, then `/vbench:verify` once tdd has built every step.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-006 and its criteria approved by a person (not yet: draft) |
| D2 Structure | train-health; no new port |
| D3 Design | the Design section and diagrams of [UC-006](README.md) |
| D4 Code | S-03: `MonitorOnboardService` |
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
| 2026-12-26 | Gate 2: run /vbench:review-usecase UC-006 on this plan? | yes | assumed: no (no one to answer; offered, not run) |
| 2026-12-26 | Approve this plan? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve this plan? | yes | yes (the user, 2026-12-26: "approve all when it's done") |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-05 blocked`, 2026-12-26. Waits for the onboard readings' format (Choices still open: `feeds/onboard`; OPEN-011) and the message broker (Choices still open: `events/broker`, `events/consumer`). The user unblocks it with `/vbench:adr` for that choice.
