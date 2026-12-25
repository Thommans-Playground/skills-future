# Plan: UC-002 Update the navigation data on the satellites

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-002-update-navigation-data` (lower case), made once the plan is approved.
**Proves:** AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09, AC-002-10, AC-002-11, AC-002-12, AC-002-13, AC-002-14 (from [UC-002.feature](UC-002.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the bottom are kept as you go, with the same step IDs.

## What we are building, and why

Every operational satellite holds a newly computed, independently checked navigation message before the one it is broadcasting expires, with no operator involved. See [the use case](README.md); it comes from REQ-001, REQ-002, REQ-008.

**Build order:** plan 1 of 14. This is the first plan: the riskiest slice. The upload cycle's computation time (NFR-003) and its timing against the time to alarm (OPEN-011) are the things most likely to be wrong, so one satellite, one station and one message go through every layer first, with a time probe. It leaves the rest of the constellation, the retries and the real adapters for later steps and plans.

**What was removed:** the store, broker and console technologies are not chosen, so no real adapter step can start yet; the plan builds the core and the ports on fakes first, and those steps are blocked until the choices are made.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-001, REQ-002, REQ-008. They are still draft: the build waits for their approval.
- The use cases it needs are done, from its `needs:` line: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: not yet. The hexagons page lists the store and broker under Choices still open, and the adapters as "not chosen"; offer `/vbench:adr` for each before S-07.
- A new service is needed: the Navigation service does not exist yet; it is scaffolded with its stack's skill (`/vbench:service`) before S-01, once the stack is chosen. What it brings is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: NavigationMessage, OrbitClockSolution, RangingMeasurement, SystemTime and their rules | Navigation · core | unit | AC-002-01 | planned |
| S-02 | The keeping ports, with in-memory fakes and their contract suite | Navigation · `NavigationMessages` | contract | AC-002-01 | planned |
| S-03 | The driven ports to other hexagons and outside systems, with fakes | Navigation · `MeasurementFeed`, `UtcReference`, `IndependentCheck`, `SatelliteStatus`, `Uplink` | contract | AC-002-01, AC-002-02, AC-002-03 | planned |
| S-04 | The shared mechanism ports, with fakes | Navigation · `EventPublisher`, `AlertSink`, `AuditTrail` | contract | AC-002-05, AC-002-06 | planned |
| S-05 | The use case behind `UpdateNavigationData`, on the fakes | Navigation · core, `UpdateNavigationData` | unit | AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09, AC-002-10, AC-002-11, AC-002-12, AC-002-13, AC-002-14 | planned |
| S-06 | A time probe for NFR-003 on the thin slice | Navigation · composition | system | AC-002-12 | planned |
| S-07 | The real adapters, through the same contract suites | Navigation · `adapters/outbound/`: MessageStore, StationDataAdapter, UplinkStationAdapter, UtcBulletinAdapter | integration | AC-002-01 | blocked |
| S-08 | The wiring, and every criterion end to end | Navigation · composition | acceptance | AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09, AC-002-10, AC-002-11, AC-002-12, AC-002-13, AC-002-14 | blocked |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 The domain: NavigationMessage, OrbitCloc"]
  S02["S-02 The keeping ports, with in-memory fakes "]
  S03["S-03 The driven ports to other hexagons and o"]
  S04["S-04 The shared mechanism ports, with fakes"]
  S05["S-05 The use case behind `UpdateNavigationDat"]
  S06["S-06 A time probe for NFR-003 on the thin sli"]
  S07["S-07 The real adapters, through the same cont"]
  S08["S-08 The wiring, and every criterion end to e"]
  S01 --> S02
  S02 --> S03
  S03 --> S04
  S04 --> S05
  S05 --> S06
  S06 --> S07
  S07 --> S08
```

## Patterns we use

### Partition (performance)

**Pattern:** Partition (performance)
**Problem:** orbit and clock for every satellite must finish within 15 minutes (NFR-003), and the work grows with the constellation
**Candidates:** one sequential batch: simple, but its time grows with every satellite added
**Chosen:** partition by satellite, run in parallel, because each satellite's solution needs only its own measurements plus the shared system time
**Look out for:** a shared clock solution couples satellites: the system time is steered once per cycle, before the partitions start

### Anti-Corruption Layer

**Pattern:** Anti-Corruption Layer
**Problem:** the UTC laboratory's bulletin and the stations' measurement formats are not ours
**Candidates:** read their formats in the core: quick, but every format change reaches the domain
**Chosen:** an adapter per outside source behind `UtcReference` and `MeasurementFeed`, because the formats belong to others
**Look out for:** a mapping bug hides in the adapter: its contract suite checks it

## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** comments that restate the code; here, the reason behind each rule (RULE-001) would be lost.
**Where it applies:** every step that writes code.
**Source:** as recorded in `plugin/reference/practices/README.md` (Software Sustainability Institute, "Writing readable source code"); not re-opened in this run, which had no web access.
**Trade-off:** a little more writing for each decision.

## The steps

### S-01 The domain: NavigationMessage, OrbitClockSolution, RangingMeasurement, SystemTime and their rules

**Why:** The rules (RULE-001, RULE-002, RULE-009, RULE-010) live in the aggregates and call nothing, so they are the cheapest place to start and everything else leans on them.

**Where it sits:** Navigation · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write NavigationMessage in `navigation/domain/` with the operations on the design class diagram: build, check, markUploaded.
2. Write OrbitClockSolution in `navigation/domain/` with the operations on the design class diagram: its fields.
3. Write RangingMeasurement in `navigation/domain/` with the operations on the design class diagram: its fields.
4. Write SystemTime in `navigation/domain/` with the operations on the design class diagram: steer.
5. Make each refused move a refusal that changes nothing and gives the operators' words from the feature file.

**Test level:** unit: the core, with no ports real.

**Check it:** Unit tests for each move and each refusal; AC-002-01 pass at unit level.

**You should see:** Every allowed move changes the state; every refused move leaves it as it was and returns the exact message.

**If it does not work:** A refusal that changes state first and then fails: test that the state is unchanged after each refusal.

**Commit:**

```text
feat(UC-002): the domain: NavigationMessage, OrbitClockSolution, RangingMeasurement, SystemTime and their rules

Refs: UC-002, AC-002-01
```

**Next:** S-02, The keeping ports, with in-memory fakes and their contract suite.

### S-02 The keeping ports, with in-memory fakes and their contract suite

**Why:** The use case saves and finds its aggregates through these ports; it comes after them because it calls them (mechanism: keeping).

**Where it sits:** Navigation · `NavigationMessages`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `NavigationMessages` in `navigation/ports/` with save(message), current(satellite).
2. Write one in-memory fake per port and one contract suite each fake must pass: save then find returns the same aggregate; a save is one transaction.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** The contract suites pass against the fakes; AC-002-01 can be set up from them.

**You should see:** Green contract tests for each keeping port.

**If it does not work:** A fake that is kinder than a real store (never fails, never conflicts): add a conflict case to the suite.

**Commit:**

```text
feat(UC-002): the keeping ports, with in-memory fakes and their contract suite

Refs: UC-002, AC-002-01
```

**Next:** S-03, The driven ports to other hexagons and outside systems, with fakes.

### S-03 The driven ports to other hexagons and outside systems, with fakes

**Why:** The flow reaches other hexagons and outside systems only through these ports; fakes let the use case be tested before any real adapter exists.

**Where it sits:** Navigation · `MeasurementFeed`, `UtcReference`, `IndependentCheck`, `SatelliteStatus`, `Uplink`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `MeasurementFeed` (since(time)) with a fake that records each call and can be told to fail.
2. Declare `UtcReference` (latestOffset()) with a fake that records each call and can be told to fail.
3. Declare `IndependentCheck` (predictedVsObserved(message)) with a fake that records each call.
4. Declare `SatelliteStatus` (inService(), mayCommandAutomatically(satellite)) with a fake that records each call.
5. Declare `Uplink` (send(satellite, message)) with a fake that records each call and can be told to fail.
6. Write a contract suite per port; the real adapter runs the same suite later.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** Each contract suite passes against its fake.

**You should see:** Green contract tests; each fake can play the failure cases the extensions need.

**If it does not work:** A contract that only covers success: give each port its failure case from the extensions.

**Commit:**

```text
feat(UC-002): the driven ports to other hexagons and outside systems, with fakes

Refs: UC-002, AC-002-01, AC-002-02, AC-002-03
```

**Next:** S-04, The shared mechanism ports, with fakes.

### S-04 The shared mechanism ports, with fakes

**Why:** Alerts, the audit trail, events and the clock are decided once on the hexagons page; this use case uses them through their ports.

**Where it sits:** Navigation · `EventPublisher`, `AlertSink`, `AuditTrail`. It reaches another hexagon only through a declared port.

**What we do:**

1. Use or declare `EventPublisher` with a fake (publish(event)).
2. Use or declare `AlertSink` with a fake (raise(alert)).
3. Use or declare `AuditTrail` with a fake (record(entry)).
4. A controllable fake clock, so time limits can be tested without waiting.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** The contract suites pass against the fakes.

**You should see:** Alerts, records and events can be read back from the fakes in tests.

**If it does not work:** A real clock in a unit test: always the fake clock.

**Commit:**

```text
feat(UC-002): the shared mechanism ports, with fakes

Refs: UC-002, AC-002-05, AC-002-06
```

**Next:** S-05, The use case behind `UpdateNavigationData`, on the fakes.

### S-05 The use case behind `UpdateNavigationData`, on the fakes

**Why:** UpdateNavigationDataService carries the main scenario and every extension; with every port faked, each criterion can be run as a fast test.

**Where it sits:** Navigation · core, `UpdateNavigationData`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write UpdateNavigationDataService implementing `UpdateNavigationData`: startUploadCycle, computeSolutions, buildMessages, checkMessage, uploadMessage.
2. Follow the design sequence diagram: the core calls only ports, never an adapter.
3. Write one test per criterion in the feature file, through the driving port, on the fakes.
4. Name the use case in the code (`Realises UC-002`).

**Test level:** unit: the core, with no ports real.

**Check it:** Every criterion, AC-002-01 to AC-002-14, passes at unit level on the fakes.

**You should see:** The whole feature file runs green in seconds.

**If it does not work:** A test that reaches into the domain object instead of going through the port: go through the port.

**Commit:**

```text
feat(UC-002): the use case behind `UpdateNavigationData`, on the fakes

Refs: UC-002, AC-002-01, AC-002-02, AC-002-03
```

**Next:** S-06, A time probe for NFR-003 on the thin slice.

### S-06 A time probe for NFR-003 on the thin slice

**Why:** This is the riskiest slice of the project: the computation of the whole constellation against its 15 minutes. A budget that cannot hold should show now, not at the load test.

**Where it sits:** Navigation · composition. It reaches another hexagon only through a declared port.

**What we do:**

1. Add a probe that stamps each hop: measurement intake, orbit and clock determination, message building, check.
2. Run one satellite, one station and one message through every layer with the fakes, then with the real store when it exists.
3. Compare each hop with its share on the hexagons page Time budget table.

**Test level:** system: the thin slice through every layer, timed.

**Check it:** AC-002-12: the probe reports each hop against its share.

**You should see:** A table of hop times under their shares.

**If it does not work:** A hop over its share: write an ISS entry and raise it before the next slice.

**Commit:**

```text
feat(UC-002): a time probe for NFR-003 on the thin slice

Refs: UC-002, AC-002-12
```

**Next:** S-07, The real adapters, through the same contract suites.

### S-07 The real adapters, through the same contract suites

**Why:** Each real adapter must pass the contract suite its fake passed, so the use case keeps working when the fakes go.

**Where it sits:** Navigation · `adapters/outbound/`: MessageStore, StationDataAdapter, UplinkStationAdapter, UtcBulletinAdapter. It reaches another hexagon only through a declared port.

**What we do:**

1. Build MessageStore and run its port's contract suite against it.
2. Build StationDataAdapter and run its port's contract suite against it.
3. Build UplinkStationAdapter and run its port's contract suite against it.
4. Build UtcBulletinAdapter and run its port's contract suite against it.

**Test level:** integration: a real adapter against its outside part.

**Check it:** Every contract suite passes against the real adapter.

**You should see:** The same green suites, now on real parts.

**If it does not work:** The adapter technology is not chosen yet: see the log.

**Commit:**

```text
feat(UC-002): the real adapters, through the same contract suites

Refs: UC-002, AC-002-01
```

**Next:** S-08, The wiring, and every criterion end to end.

### S-08 The wiring, and every criterion end to end

**Why:** At criticality C4 every criterion needs an acceptance test (integrity.py).

**Where it sits:** Navigation · composition. It reaches another hexagon only through a declared port.

**What we do:**

1. Wire the real adapters in the composition root.
2. Run the feature file as acceptance tests against the wired hexagon.

**Test level:** acceptance: each criterion, as C4 needs.

**Check it:** AC-002-01 to AC-002-14 pass at acceptance level; `integrity.py --tests` shows them proved.

**You should see:** The feature file green end to end.

**If it does not work:** A criterion that passes on fakes but not wired: compare the adapter with its contract suite first.

**Commit:**

```text
feat(UC-002): the wiring, and every criterion end to end

Refs: UC-002, AC-002-01, AC-002-02, AC-002-03
```

**Next:** the log, then `/vbench:verify`.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-002 and its criteria, once approved (still draft) |
| D2 Structure | the Navigation hexagon; its aggregates and ports are on the hexagons page |
| D3 Design | the Design section and diagrams of [the use case](README.md) |
| D4 Code | S-06 and earlier: behind `UpdateNavigationData`, naming UC-002 |
| D5 Unit and integration | S-01 to S-07 |
| D6 System | S-08 |
| D7 Static | lint, types and the whole suite, before each commit |
| D8 Trace | `check.py`, `coverage.py UC-002` and `integrity.py --tests` |

## Findings and references

None yet. The research helper was not run: this run had no web access.

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-002 on this plan? | yes | not asked: nobody could answer; left for the user |
| 2026-12-25 | Approve this plan? | yes | not asked: the plan stays proposed |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-07 blocked`, 2026-12-25. Waits for the technology choices still open on the hexagons page (store, broker, the adapters marked "not chosen"); `/vbench:adr` can unblock it, with the user.
- `S-08 blocked`, 2026-12-25. Waits for the technology choices still open on the hexagons page (store, broker, and the real adapters of S-07); `/vbench:adr` can unblock it, with the user.
