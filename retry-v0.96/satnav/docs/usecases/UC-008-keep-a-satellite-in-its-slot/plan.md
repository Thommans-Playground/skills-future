# Plan: UC-008 Keep a satellite in its orbital slot

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-008-keep-a-satellite-in-its-slot` (lower case), made once the plan is approved.
**Proves:** AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09, AC-008-10, AC-008-11, AC-008-12, AC-008-13, AC-008-14, AC-008-15, AC-008-16 (from [UC-008.feature](UC-008.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the bottom are kept as you go, with the same step IDs.

## What we are building, and why

A satellite drifting towards the edge of its slot is moved back by a planned, approved burn, and users are never given its signal as usable while it moves. See [the use case](README.md); it comes from REQ-010, REQ-002.

**Build order:** plan 7 of 14. Ordered by `order.py`'s waves, then by risk.

**What was removed:** the store, broker and console technologies are not chosen, so no real adapter step can start yet; the plan builds the core and the ports on fakes first, and those steps are blocked until the choices are made.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-010, REQ-002. They are still draft: the build waits for their approval.
- The use cases it needs are done, from its `needs:` line: UC-005.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: not yet. The hexagons page lists the store and broker under Choices still open, and the adapters as "not chosen"; offer `/vbench:adr` for each before S-06.
- A new service is needed: the Constellation service does not exist yet; it is scaffolded with its stack's skill (`/vbench:service`) before S-01, once the stack is chosen. What it brings is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: Manoeuvre, Satellite, OrbitalSlot and their rules | Constellation · core | unit | AC-008-08, AC-008-13, AC-008-15 | planned |
| S-02 | The keeping ports, with in-memory fakes and their contract suite | Constellation · `Manoeuvres`, `Satellites` | contract | AC-008-01 | planned |
| S-03 | The driven ports to other hexagons and outside systems, with fakes | Constellation · `SatelliteLink`, `HealthFlag`, `NoticePublisher` | contract | AC-008-01, AC-008-02, AC-008-03 | planned |
| S-04 | The shared mechanism ports, with fakes | Constellation · `EventPublisher`, `Clock`, `AlertSink`, `AuditTrail` | contract | AC-008-03, AC-008-05 | planned |
| S-05 | The use case behind `KeepStation`, on the fakes | Constellation · core, `KeepStation` | unit | AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09, AC-008-10, AC-008-11, AC-008-12, AC-008-13, AC-008-14, AC-008-15, AC-008-16 | planned |
| S-06 | The real adapters, through the same contract suites | Constellation · `adapters/outbound/`: ConstellationStore, TelemetryCommandAdapter | integration | AC-008-01 | blocked |
| S-07 | The wiring, and every criterion end to end | Constellation · composition | acceptance | AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09, AC-008-10, AC-008-11, AC-008-12, AC-008-13, AC-008-14, AC-008-15, AC-008-16 | blocked |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 The domain: Manoeuvre, Satellite, Orbita"]
  S02["S-02 The keeping ports, with in-memory fakes "]
  S03["S-03 The driven ports to other hexagons and o"]
  S04["S-04 The shared mechanism ports, with fakes"]
  S05["S-05 The use case behind `KeepStation`, on th"]
  S06["S-06 The real adapters, through the same cont"]
  S07["S-07 The wiring, and every criterion end to e"]
  S01 --> S02
  S02 --> S03
  S03 --> S04
  S04 --> S05
  S05 --> S06
  S06 --> S07
```

## Patterns we use

### Command

**Pattern:** Command
**Problem:** burn commands are approved, recorded, then sent
**Candidates:** send directly
**Chosen:** a recorded telecommand per burn, because RULE-010 and the approval must be kept with it
**Look out for:** see UC-006

### Circuit Breaker

**Pattern:** Circuit Breaker
**Problem:** none: the burn is not retried automatically
**Candidates:** retry the burn on a failed send
**Chosen:** no automatic retry, because a repeated burn is unsafe; a failed burn raises an anomaly
**Look out for:** nothing to build

## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** comments that restate the code; here, the reason behind each rule (RULE-008) would be lost.
**Where it applies:** every step that writes code.
**Source:** as recorded in `plugin/reference/practices/README.md` (Software Sustainability Institute, "Writing readable source code"); not re-opened in this run, which had no web access.
**Trade-off:** a little more writing for each decision.

## The steps

### S-01 The domain: Manoeuvre, Satellite, OrbitalSlot and their rules

**Why:** The rules (RULE-008, RULE-009, RULE-010) live in the aggregates and call nothing, so they are the cheapest place to start and everything else leans on them.

**Where it sits:** Constellation · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write Manoeuvre in `constellation/domain/` with the operations on the design class diagram: plan, approve, start, complete, cancel.
2. Write Satellite in `constellation/domain/` with the operations on the design class diagram: markUnusable, restore.
3. Write OrbitalSlot in `constellation/domain/` with the operations on the design class diagram: contains.
4. Make each refused move a refusal that changes nothing and gives the operators' words from the feature file.

**Test level:** unit: the core, with no ports real.

**Check it:** Unit tests for each move and each refusal; AC-008-08, AC-008-13, AC-008-15 pass at unit level.

**You should see:** Every allowed move changes the state; every refused move leaves it as it was and returns the exact message.

**If it does not work:** A refusal that changes state first and then fails: test that the state is unchanged after each refusal.

**Commit:**

```text
feat(UC-008): the domain: Manoeuvre, Satellite, OrbitalSlot and their rules

Refs: UC-008, AC-008-08, AC-008-13, AC-008-15
```

**Next:** S-02, The keeping ports, with in-memory fakes and their contract suite.

### S-02 The keeping ports, with in-memory fakes and their contract suite

**Why:** The use case saves and finds its aggregates through these ports; it comes after them because it calls them (mechanism: keeping).

**Where it sits:** Constellation · `Manoeuvres`, `Satellites`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `Manoeuvres` in `constellation/ports/` with save(manoeuvre), find(id).
2. Declare `Satellites` in `constellation/ports/` with find(id), save(satellite).
3. Write one in-memory fake per port and one contract suite each fake must pass: save then find returns the same aggregate; a save is one transaction.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** The contract suites pass against the fakes; AC-008-01 can be set up from them.

**You should see:** Green contract tests for each keeping port.

**If it does not work:** A fake that is kinder than a real store (never fails, never conflicts): add a conflict case to the suite.

**Commit:**

```text
feat(UC-008): the keeping ports, with in-memory fakes and their contract suite

Refs: UC-008, AC-008-01
```

**Next:** S-03, The driven ports to other hexagons and outside systems, with fakes.

### S-03 The driven ports to other hexagons and outside systems, with fakes

**Why:** The flow reaches other hexagons and outside systems only through these ports; fakes let the use case be tested before any real adapter exists.

**Where it sits:** Constellation · `SatelliteLink`, `HealthFlag`, `NoticePublisher`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `SatelliteLink` (command(satellite, telecommand), track(satellite)) with a fake that records each call and can be told to fail.
2. Declare `HealthFlag` (setUnusable(satellite), setUsable(satellite)) with a fake that records each call.
3. Declare `NoticePublisher` (publish(notice), change(notice), cancel(notice), listNotices()) with a fake that records each call.
4. Write a contract suite per port; the real adapter runs the same suite later.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** Each contract suite passes against its fake.

**You should see:** Green contract tests; each fake can play the failure cases the extensions need.

**If it does not work:** A contract that only covers success: give each port its failure case from the extensions.

**Commit:**

```text
feat(UC-008): the driven ports to other hexagons and outside systems, with fakes

Refs: UC-008, AC-008-01, AC-008-02, AC-008-03
```

**Next:** S-04, The shared mechanism ports, with fakes.

### S-04 The shared mechanism ports, with fakes

**Why:** Alerts, the audit trail, events and the clock are decided once on the hexagons page; this use case uses them through their ports.

**Where it sits:** Constellation · `EventPublisher`, `Clock`, `AlertSink`, `AuditTrail`. It reaches another hexagon only through a declared port.

**What we do:**

1. Use or declare `EventPublisher` with a fake (publish(event)).
2. Use or declare `Clock` with a fake (now()).
3. Use or declare `AlertSink` with a fake (raise(alert)).
4. Use or declare `AuditTrail` with a fake (record(entry)).
5. A controllable fake clock, so time limits can be tested without waiting.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** The contract suites pass against the fakes.

**You should see:** Alerts, records and events can be read back from the fakes in tests.

**If it does not work:** A real clock in a unit test: always the fake clock.

**Commit:**

```text
feat(UC-008): the shared mechanism ports, with fakes

Refs: UC-008, AC-008-03, AC-008-05
```

**Next:** S-05, The use case behind `KeepStation`, on the fakes.

### S-05 The use case behind `KeepStation`, on the fakes

**Why:** KeepStationService carries the main scenario and every extension; with every port faked, each criterion can be run as a fast test.

**Where it sits:** Constellation · core, `KeepStation`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write KeepStationService implementing `KeepStation`: predictDrift, planManoeuvre, changeManoeuvre, approveManoeuvre, commandBurn, confirmOrbit, cancelManoeuvre.
2. Follow the design sequence diagram: the core calls only ports, never an adapter.
3. Write one test per criterion in the feature file, through the driving port, on the fakes.
4. Name the use case in the code (`Realises UC-008`).

**Test level:** unit: the core, with no ports real.

**Check it:** Every criterion, AC-008-01 to AC-008-16, passes at unit level on the fakes.

**You should see:** The whole feature file runs green in seconds.

**If it does not work:** A test that reaches into the domain object instead of going through the port: go through the port.

**Commit:**

```text
feat(UC-008): the use case behind `KeepStation`, on the fakes

Refs: UC-008, AC-008-01, AC-008-02, AC-008-03
```

**Next:** S-06, The real adapters, through the same contract suites.

### S-06 The real adapters, through the same contract suites

**Why:** Each real adapter must pass the contract suite its fake passed, so the use case keeps working when the fakes go.

**Where it sits:** Constellation · `adapters/outbound/`: ConstellationStore, TelemetryCommandAdapter. It reaches another hexagon only through a declared port.

**What we do:**

1. Build ConstellationStore and run its port's contract suite against it.
2. Build TelemetryCommandAdapter and run its port's contract suite against it.

**Test level:** integration: a real adapter against its outside part.

**Check it:** Every contract suite passes against the real adapter.

**You should see:** The same green suites, now on real parts.

**If it does not work:** The adapter technology is not chosen yet: see the log.

**Commit:**

```text
feat(UC-008): the real adapters, through the same contract suites

Refs: UC-008, AC-008-01
```

**Next:** S-07, The wiring, and every criterion end to end.

### S-07 The wiring, and every criterion end to end

**Why:** At criticality C4 every criterion needs an acceptance test (integrity.py).

**Where it sits:** Constellation · composition. It reaches another hexagon only through a declared port.

**What we do:**

1. Wire the real adapters in the composition root.
2. Run the feature file as acceptance tests against the wired hexagon.

**Test level:** acceptance: each criterion, as C4 needs.

**Check it:** AC-008-01 to AC-008-16 pass at acceptance level; `integrity.py --tests` shows them proved.

**You should see:** The feature file green end to end.

**If it does not work:** A criterion that passes on fakes but not wired: compare the adapter with its contract suite first.

**Commit:**

```text
feat(UC-008): the wiring, and every criterion end to end

Refs: UC-008, AC-008-01, AC-008-02, AC-008-03
```

**Next:** the log, then `/vbench:verify`.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-008 and its criteria, once approved (still draft) |
| D2 Structure | the Constellation hexagon; its aggregates and ports are on the hexagons page |
| D3 Design | the Design section and diagrams of [the use case](README.md) |
| D4 Code | S-05 and earlier: behind `KeepStation`, naming UC-008 |
| D5 Unit and integration | S-01 to S-06 |
| D6 System | S-07 |
| D7 Static | lint, types and the whole suite, before each commit |
| D8 Trace | `check.py`, `coverage.py UC-008` and `integrity.py --tests` |

## Findings and references

None yet. The research helper was not run: this run had no web access.

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-008 on this plan? | yes | not asked: nobody could answer; left for the user |
| 2026-12-25 | Approve this plan? | yes | not asked: the plan stays proposed |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-06 blocked`, 2026-12-25. Waits for the technology choices still open on the hexagons page (store, broker, the adapters marked "not chosen"); `/vbench:adr` can unblock it, with the user.
- `S-07 blocked`, 2026-12-25. Waits for the technology choices still open on the hexagons page (store, broker, and the real adapters of S-06); `/vbench:adr` can unblock it, with the user.
