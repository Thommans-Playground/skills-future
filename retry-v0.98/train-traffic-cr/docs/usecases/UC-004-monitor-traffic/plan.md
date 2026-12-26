# Plan: UC-004 Monitor traffic

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-004-monitor-traffic` (lower case), made once the plan is approved.
**Proves:** AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-07, AC-004-08 (from [UC-004.feature](UC-004.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the bottom are kept as you go, with the same step IDs.

## What we are building, and why

Afterwards a dispatcher sees every train of the region on one picture and is alerted when one is off its plan or lost. See [the use case](README.md); it cites REQ-006, REQ-005, FR-009, FR-010, FR-011, NFR-007, NFR-009.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-006, REQ-005, FR-009, FR-010, FR-011, NFR-007, NFR-009. **Not yet:** they are draft, and so is UC-004; this plan waits for both approvals.
- The use cases it needs are done, from its `needs:` line: UC-001, UC-003.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: `api/monitoring`, `store/postgres` and `push/websocket` are chosen; `events/consumer` is not (Choices still open). The screen is the Next.js `console`.
- The service `monitoring-service` does not exist yet: scaffold it with `/vbench:service` (Python, FastAPI, the stack default) before S-01. It brings a Postgres, a container image, health checks and metrics; this slice needs the Postgres and the health check now, and leaves the metrics dashboards for later (assumed: the recommendation for a project with no type set). The `console` front end is scaffolded with `/vbench:frontend-service`.

**Dropped or reused before writing steps:** no alert acknowledgement (out for now); no map: a list by section first.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Alert, DeviationTolerance and RegionPicture | traffic-monitoring · core | unit | AC-004-02, AC-004-03 | planned |
| S-02 | monitoring.Store and monitoring.ConsolePush, with fakes | traffic-monitoring · `monitoring.Store`, `monitoring.ConsolePush` | contract | AC-004-05, AC-004-08 | planned |
| S-03 | MonitorTrafficService on the fakes | traffic-monitoring · core, `monitoring.RegionPicture`, `monitoring.Alerts`, `monitoring.OnEvents` | unit | AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-08 | planned |
| S-04 | store/postgres, push/websocket and api/monitoring | traffic-monitoring · `adapters/outbound/store_postgres`, `adapters/outbound/push_websocket`, `adapters/inbound/api_monitoring` | integration | AC-004-05, AC-004-06, AC-004-08 | planned |
| S-05 | events/consumer | traffic-monitoring · `adapters/inbound/events_consumer` | integration | AC-004-02, AC-004-04 | blocked |
| S-06 | the console screen, the wiring and each criterion end to end | traffic-monitoring · composition | acceptance | AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-07, AC-004-08 | planned |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 alerts and tolerance"]
  S02["S-02 driven ports"]
  S03["S-03 use case on fakes"]
  S04["S-04 real adapters"]
  S05["S-05 events in"]
  S06["S-06 console and acceptance"]
  S01 --> S02
  S02 --> S03
  S03 --> S04
  S04 --> S05
  S05 --> S06
```

## Patterns we use

### Read Model

**Pattern:** Read Model
**Problem:** the picture needs each train's position, status and route together, from three hexagons.
**Candidates:** call the three services on each load (plain code): too slow for 1 s and couples the hexagons.
**Chosen:** a read model kept from events, because the screen then reads one table.
**Look out for:** it lags the events; the picture shows each fix's time so a stale train looks stale.

### Idempotent Consumer

**Pattern:** Idempotent Consumer
**Problem:** the broker delivers at least once, so an event can raise an alert twice.
**Candidates:** none safe: alerts are not naturally repeatable.
**Chosen:** record each event ID with the work, because it costs one insert.
**Look out for:** the seen table grows; it is pruned after the broker's redelivery window.


## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, safety rules (RULE-008, RULE-009) whose reasons live only in someone's head; a comment that restates the code hides the reason when the rule is later changed.
**Where it applies:** S-01, S-03
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (as recorded in VBench's practices library; not opened again here, web access was off). Quote: "Why certain design or implementation decisions were adopted, especially in cases where the decision may seem counter-intuitive."
**Trade-off:** a little more writing for each rule, which is cheap next to a rule changed without knowing why.

## The steps

### S-01 Alert, DeviationTolerance and RegionPicture

**Why:** The rules RULE-008 and RULE-009 call nothing.

**Where it sits:** traffic-monitoring · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `DeviationTolerance.isOffPlan`.
2. Write `Alert.raise` and `clear`.
3. Write `RegionPicture.update`.

**Test level:** unit: the core calls nothing, so plain unit tests prove its rules fast and alone

**Check it:** AC-004-02, AC-004-03: the outline rows pass

**You should see:** green; 250 yards off raises, 150 does not

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): add alerts and the tolerance

The rules RULE-008 and RULE-009 call nothing.

Refs: UC-004, AC-004-02, AC-004-03
```

**Next:** S-02, monitoring.Store and monitoring.ConsolePush, with fakes

### S-02 monitoring.Store and monitoring.ConsolePush, with fakes

**Why:** The use case calls them.

**Where it sits:** traffic-monitoring · ports `monitoring.Store` (call), `monitoring.ConsolePush` (event). It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the ports, fakes and suites; a seen event is remembered; a push reaches the region's consoles only.

**Test level:** contract: one suite states what the port promises; it runs here against the fake adapter and later against the real one

**Check it:** AC-004-05, AC-004-08: the suites pass

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): add monitoring ports and fakes

The use case calls them.

Refs: UC-004, AC-004-05, AC-004-08
```

**Next:** S-03, MonitorTrafficService on the fakes

### S-03 MonitorTrafficService on the fakes

**Why:** Every flow without real systems.

**Where it sits:** traffic-monitoring · core, driving ports. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the three operations; drop events seen before.

**Test level:** unit: the use case runs on the fakes, so every flow and extension is proved without a database or broker

**Check it:** AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-08: each criterion as a unit test

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): add MonitorTrafficService

Every flow without real systems.

Refs: UC-004, AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-08
```

**Next:** S-04, store/postgres, push/websocket and api/monitoring

### S-04 store/postgres, push/websocket and api/monitoring

**Why:** Chosen technology.

**Where it sits:** traffic-monitoring · adapters. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the adapters; run S-02's suites against them.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-004-05, AC-004-06, AC-004-08: the suites pass

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): add monitoring adapters

Chosen technology.

Refs: UC-004, AC-004-05, AC-004-06, AC-004-08
```

**Next:** S-05, events/consumer

### S-05 events/consumer

**Why:** Events from the other hexagons reach the use case.

**Where it sits:** traffic-monitoring · adapter `events/consumer`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the consumer for the chosen broker.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-004-02, AC-004-04: position events raise and clear alerts

**You should see:** an alert appears from a real event

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): add the monitoring event consumer

Events from the other hexagons reach the use case.

Refs: UC-004, AC-004-02, AC-004-04
```

**Next:** S-06, the console screen, the wiring and each criterion end to end

### S-06 the console screen, the wiring and each criterion end to end

**Why:** Last, the screen and the parts are joined.

**Where it sits:** traffic-monitoring · composition root and the `console`. It reaches another hexagon only through a declared port.

**What we do:**

1. Build the region picture and alert list in the console, following the Screens part of `plugin/reference/standards.md`: every alert readable without colour alone, keyboard reachable, its time shown.
2. Run UC-004.feature; AC-004-07 with a probe on the picture's load.

**Test level:** acceptance: each criterion runs end to end through the wired service, as the .feature says

**Check it:** AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-07, AC-004-08: every scenario passes

**You should see:** the whole feature green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): add the region picture and run UC-004 end to end

Last, the screen and the parts are joined.

Refs: UC-004, AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-07, AC-004-08
```

**Next:** the log, then `/vbench:verify` once tdd has built every step.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-004 and its criteria approved by a person (not yet: draft) |
| D2 Structure | traffic-monitoring; no new port |
| D3 Design | the Design section and diagrams of [UC-004](README.md) |
| D4 Code | S-03: `MonitorTrafficService` behind its driving ports |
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
| 2026-12-26 | Gate 2: run /vbench:review-usecase UC-004 on this plan? | yes | assumed: no (no one to answer; offered, not run) |
| 2026-12-26 | Approve this plan? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve this plan? | yes | yes (the user, 2026-12-26: "approve all when it's done") |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-05 blocked`, 2026-12-26. Waits for the message broker (Choices still open: `events/broker`, `events/consumer`). The user unblocks it with `/vbench:adr` for that choice.
