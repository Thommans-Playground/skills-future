# Plan: UC-001 Track train location

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-001-track-train-location` (lower case), made once the plan is approved.
**Proves:** AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10 (from [UC-001.feature](UC-001.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the bottom are kept as you go, with the same step IDs.

## What we are building, and why

Afterwards every train's position and speed are known to within 10 yards and 1.5 mph, with whether it is tracked, degraded or lost. Routing, monitoring and collision avoidance all act on these positions, so this comes first. See [the use case](README.md); it cites REQ-005, REQ-014, FR-007, FR-008, FR-009, NFR-001, NFR-002, NFR-004, NFR-010.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-005, REQ-014, FR-007, FR-008, FR-009, NFR-001, NFR-002, NFR-004, NFR-010. **Not yet:** they are draft, and so is UC-001; this plan waits for both approvals.
- The use cases it needs are done, from its `needs:` line: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: `store/postgres`, `timer/reporting`, `railway/client` and `clock/system` are chosen on the hexagons page; `feeds/gps`, `feeds/location-sensors` and `events/broker` are not (Choices still open): offer `/vbench:adr` for each. Their steps are written and logged as blocked.
- The service `tracking-service` does not exist yet: scaffold it with `/vbench:service` (Python, FastAPI, the stack default) before S-01. It brings a Postgres, a container image, health checks and metrics; this slice needs the Postgres and the health check now, and leaves the metrics dashboards for later (assumed: the recommendation for a project with no type set).

**Dropped or reused before writing steps:** no position history screen: the region picture (UC-004) shows the latest fix; no Kalman filter library is chosen here, the estimator is one Strategy behind which one can go later.

**The biggest risk first:** the feeds. Whether the sensors and GPS give fixes good to 10 yards and 1.5 mph is the least known thing in the project (OPEN-002). This thin slice runs one GPS reading and one sensor reading through every layer, with fakes for the feeds until their ADR, and S-08 times each hop.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | PositionFix and its accuracy rule | train-tracking · core | unit | AC-001-06 | planned |
| S-02 | TrackedTrain and its states | train-tracking · core | unit | AC-001-02, AC-001-03, AC-001-05 | planned |
| S-03 | tracking.Store, tracking.Network and tracking.Clock, with fakes | train-tracking · `tracking.Store`, `tracking.Network`, `tracking.Clock` | contract | AC-001-07, AC-001-08 | planned |
| S-04 | tracking.Events, with a fake that keeps an outbox | train-tracking · `tracking.Events` | contract | AC-001-01, AC-001-04 | planned |
| S-05 | TrackTrainService on the fakes | train-tracking · core, `tracking.ReceiveReadings`, `tracking.CheckReporting` | unit | AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08 | planned |
| S-06 | store/postgres, railway/client and timer/reporting | train-tracking · `adapters/outbound/store_postgres`, `adapters/outbound/railway_client`, `adapters/inbound/timer_reporting` | integration | AC-001-07, AC-001-08, AC-001-04 | planned |
| S-07 | feeds/gps, feeds/location-sensors and events/broker | train-tracking · `adapters/inbound/feeds_gps`, `adapters/inbound/feeds_location_sensors`, `adapters/outbound/events_broker` | integration | AC-001-01, AC-001-02 | blocked |
| S-08 | a time probe on each hop | train-tracking · composition | system | AC-001-01 | planned |
| S-09 | the wiring, and each criterion end to end | train-tracking · composition | acceptance | AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10 | planned |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 fix and accuracy"]
  S02["S-02 tracked train states"]
  S03["S-03 driven ports and fakes"]
  S04["S-04 events port"]
  S05["S-05 use case on fakes"]
  S06["S-06 real adapters (chosen)"]
  S07["S-07 real feeds and broker"]
  S08["S-08 time probe"]
  S09["S-09 wiring and acceptance"]
  S01 --> S02
  S02 --> S03
  S03 --> S04
  S04 --> S05
  S05 --> S06
  S06 --> S07
  S07 --> S08
  S08 --> S09
```

## Patterns we use

### Transactional Outbox

**Pattern:** Transactional Outbox
**Problem:** a position fix is saved and then announced; if the announcement is lost after the save, routing, monitoring and collision avoidance never hear of it.
**Candidates:** publish straight after the save (plain code): loses the event if the process dies between the two; a distributed transaction: the broker is not chosen and may not take part in one.
**Chosen:** an outbox table written in the same transaction as the change, sent by a relay, because it needs nothing from the broker but at-least-once delivery.
**Look out for:** consumers must drop repeats (Idempotent Consumer); the relay's delay counts against the time budget.

```mermaid
flowchart LR
  Service --> Tx["one transaction: change + outbox row"]
  Tx --> Relay
  Relay --> Broker["events/broker (not chosen)"]
```

### Strategy

**Pattern:** Strategy
**Problem:** how readings become a fix will change once the sensors are known (OPEN-002).
**Candidates:** one function (plain code): fine today, but a better estimator would rewrite the use case; a filter library now: chosen before the sensors are.
**Chosen:** `PositionEstimator` as a Strategy with one simple method, because the method can change without touching the rest.
**Look out for:** a Strategy with one variant forever is ceremony: drop it if no second estimator arrives.

```mermaid
flowchart LR
  Service --> Port["PositionEstimator"]
  Port --> A["simple: GPS, else sensors"]
  Port --> B["filter (later)"]
```


## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, safety rules (RULE-005, RULE-006, RULE-007) whose reasons live only in someone's head; a comment that restates the code hides the reason when the rule is later changed.
**Where it applies:** S-01, S-02, S-05
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (as recorded in VBench's practices library; not opened again here, web access was off). Quote: "Why certain design or implementation decisions were adopted, especially in cases where the decision may seem counter-intuitive."
**Trade-off:** a little more writing for each rule, which is cheap next to a rule changed without knowing why.

## The steps

### S-01 PositionFix and its accuracy rule

**Why:** The fix is the smallest thing with a rule (RULE-007), and everything else uses it.

**Where it sits:** train-tracking · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `PositionFix` with section, offset, speed, time, both estimated errors and whether GPS was used.
2. Write `isAccurate()`: errors at most 10 yards and 1.5 mph.

**Test level:** unit: the core calls nothing, so plain unit tests prove its rules fast and alone

**Check it:** AC-001-06: the outline's three rows pass as unit tests

**You should see:** three green tests; a fix of 12 yards is not accurate

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): add PositionFix and its accuracy rule

The fix is the smallest thing with a rule (RULE-007), and everything else uses it.

Refs: UC-001, AC-001-06
```

**Next:** S-02, TrackedTrain and its states

### S-02 TrackedTrain and its states

**Why:** The status moves (RULE-005, RULE-006) are the heart of the use case and call nothing.

**Where it sits:** train-tracking · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `TrackedTrain.record(fix)`: tracked with GPS, degraded without (RULE-005).
2. Write `markLostIfSilent(now)` (RULE-006).
3. Write `PositionEstimator.estimate(readings)` as a Strategy with one simple method: GPS where present, else the sensors.

**Test level:** unit: the core calls nothing, so plain unit tests prove its rules fast and alone

**Check it:** AC-001-02, AC-001-03, AC-001-05: each move of the TrackedTrain lifecycle has a test

**You should see:** a test per move, all green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): add TrackedTrain states and the estimator

The status moves (RULE-005, RULE-006) are the heart of the use case and call nothing.

Refs: UC-001, AC-001-02, AC-001-03, AC-001-05
```

**Next:** S-03, tracking.Store, tracking.Network and tracking.Clock, with fakes

### S-03 tracking.Store, tracking.Network and tracking.Clock, with fakes

**Why:** The use case calls these ports, so they come before it.

**Where it sits:** train-tracking · ports `tracking.Store`, `tracking.Network`, `tracking.Clock` (call), in `ports/`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the three ports.
2. Write in-memory fakes.
3. Write one contract suite per port: a saved train is found; a reading seen twice is refused by the store's unique guard; an unknown train is not known.

**Test level:** contract: one suite states what the port promises; it runs here against the fake adapter and later against the real one

**Check it:** AC-001-07, AC-001-08: the suites pass against the fakes

**You should see:** green contract suites

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): add tracking driven ports, fakes and contracts

The use case calls these ports, so they come before it.

Refs: UC-001, AC-001-07, AC-001-08
```

**Next:** S-04, tracking.Events, with a fake that keeps an outbox

### S-04 tracking.Events, with a fake that keeps an outbox

**Why:** The use case announces position.determined and position.lost.

**Where it sits:** train-tracking · port `tracking.Events` (event). It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the port.
2. Write a fake that records published events.
3. Contract: an event published after a save is delivered once per save.

**Test level:** contract: one suite states what the port promises; it runs here against the fake adapter and later against the real one

**Check it:** AC-001-01, AC-001-04: the suite passes against the fake

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): add tracking.Events port and fake

The use case announces position.

Refs: UC-001, AC-001-01, AC-001-04
```

**Next:** S-05, TrackTrainService on the fakes

### S-05 TrackTrainService on the fakes

**Why:** Every flow and extension can now be proved without any real system.

**Where it sits:** train-tracking · core, driving ports `tracking.ReceiveReadings` and `tracking.CheckReporting`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `receiveReading` and `checkReporting` as the design sequence shows.
2. Run each criterion as a unit test on the fakes.

**Test level:** unit: the use case runs on the fakes, so every flow and extension is proved without a database or broker

**Check it:** AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08: every listed criterion passes on the fakes

**You should see:** all green; a silent train is lost and position.lost is published

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): add TrackTrainService

Every flow and extension can now be proved without any real system.

Refs: UC-001, AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08
```

**Next:** S-06, store/postgres, railway/client and timer/reporting

### S-06 store/postgres, railway/client and timer/reporting

**Why:** These adapters' technology is chosen, so they can be built now.

**Where it sits:** train-tracking · adapters `store/postgres`, `railway/client`, `timer/reporting`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the Postgres adapter and its tables from the data page.
2. Write the railway client over `api/railway`.
3. Run S-03's contract suites against them.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-001-07, AC-001-08, AC-001-04: the same contract suites pass against the real adapters

**You should see:** green against a Postgres in a container

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): add tracking Postgres, railway client and timer adapters

These adapters' technology is chosen, so they can be built now.

Refs: UC-001, AC-001-07, AC-001-08, AC-001-04
```

**Next:** S-07, feeds/gps, feeds/location-sensors and events/broker

### S-07 feeds/gps, feeds/location-sensors and events/broker

**Why:** The real feeds turn each sensor's format into a SensorReading (Anti-Corruption Layer).

**Where it sits:** train-tracking · adapters `feeds/gps`, `feeds/location-sensors`, `events/broker`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write each feed adapter for the chosen receivers and sensors.
2. Write the broker adapter and the outbox relay.
3. Run S-04's contract suite against the broker adapter.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-001-01, AC-001-02: readings from a real receiver reach the core; the contract suite passes against the broker

**You should see:** real readings become fixes

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): add the GPS and sensor feeds and the broker adapter

The real feeds turn each sensor's format into a SensorReading (Anti-Corruption Layer).

Refs: UC-001, AC-001-01, AC-001-02
```

**Next:** S-08, a time probe on each hop

### S-08 a time probe on each hop

**Why:** Position fixes feed the 1-second budgets of NFR-009 and NFR-011, so the first slice measures its time.

**Where it sits:** train-tracking · composition root. It reaches another hexagon only through a declared port.

**What we do:**

1. Add a timer around the feed, the estimate, the save and the publish.
2. Report each against its share on the hexagons page's Time budget.

**Test level:** system: the time is measured across the real hops, against each hop's share of the budget

**Check it:** AC-001-01: a fix is published well inside its share

**You should see:** each hop's time in the log, all inside its share

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): add a time probe on the tracking path

Position fixes feed the 1-second budgets of NFR-009 and NFR-011, so the first slice measures its time.

Refs: UC-001, AC-001-01
```

**Next:** S-09, the wiring, and each criterion end to end

### S-09 the wiring, and each criterion end to end

**Why:** Last, the parts are joined and the .feature runs as written.

**Where it sits:** train-tracking · composition root. It reaches another hexagon only through a declared port.

**What we do:**

1. Wire the service in its composition root.
2. Run UC-001.feature through it; AC-001-09 runs on a test train past surveyed points, AC-001-10 as the layer check.

**Test level:** acceptance: each criterion runs end to end through the wired service, as the .feature says

**Check it:** AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10: every scenario of UC-001.feature passes

**You should see:** the whole feature green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): wire tracking-service and run UC-001 end to end

Last, the parts are joined and the .

Refs: UC-001, AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10
```

**Next:** the log, then `/vbench:verify` once tdd has built every step.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-001 and its criteria approved by a person (not yet: draft) |
| D2 Structure | train-tracking; the port `tracking.Network` is on the hexagons page |
| D3 Design | the Design section and diagrams of [UC-001](README.md) |
| D4 Code | S-05: `TrackTrainService` behind `tracking.ReceiveReadings`, naming UC-001 |
| D5 Unit and integration | S-01 to S-07 |
| D6 System | S-09 |
| D7 Static | lint and type checks clean, and the whole suite green, before the last commit |
| D8 Trace | `check.py` Broken 0 and `coverage.py`: every AC above named by a test |

## Findings and references

None yet: the research helper was not run, because web access was off for this run. Offer it again before the build.

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Gate 2: run /vbench:review-usecase UC-001 on this plan? | yes | assumed: no (no one to answer; offered, not run) |
| 2026-12-26 | Approve this plan? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve this plan? | yes | yes (the user, 2026-12-26: "approve all when it's done") |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-07 blocked`, 2026-12-26. Waits for the message broker (Choices still open: `events/broker`, `events/consumer`) and the GPS receivers and own sensors (Choices still open: `feeds/gps`, `feeds/location-sensors`; OPEN-002). The user unblocks it with `/vbench:adr` for that choice.
