# Plan: UC-009 Retire a satellite

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-009-retire-a-satellite` (lower case), made once the plan is approved.
**Proves:** AC-009-01, AC-009-02, AC-009-03, AC-009-04, AC-009-05, AC-009-06, AC-009-07 (from [UC-009.feature](UC-009.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the bottom are kept as you go, with the same step IDs.

## What we are building, and why

A satellite at the end of its life, or failed, is moved out of its slot to a disposal orbit and made safe, its slot is free, and users were told in advance. See [the use case](README.md); it comes from REQ-011, REQ-012.

**Build order:** plan 9 of 14. Ordered by `order.py`'s waves, then by risk.

**What was removed:** the store, broker and console technologies are not chosen, so no real adapter step can start yet; the plan builds the core and the ports on fakes first, and those steps are blocked until the choices are made.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-011, REQ-012. They are still draft: the build waits for their approval.
- The use cases it needs are done, from its `needs:` line: UC-005.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: not yet. The hexagons page lists the store and broker under Choices still open, and the adapters as "not chosen"; offer `/vbench:adr` for each before S-06.
- A new service is needed: the Constellation service does not exist yet; it is scaffolded with its stack's skill (`/vbench:service`) before S-01, once the stack is chosen. What it brings is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: Satellite, Manoeuvre, OrbitalSlot and their rules | Constellation · core | unit | AC-009-02 | planned |
| S-02 | The keeping ports, with in-memory fakes and their contract suite | Constellation · `Satellites`, `OrbitalSlots`, `Manoeuvres` | contract | AC-009-01 | planned |
| S-03 | The driven ports to other hexagons and outside systems, with fakes | Constellation · `NoticePublisher`, `SatelliteLink` | contract | AC-009-01, AC-009-02, AC-009-03 | planned |
| S-04 | The shared mechanism ports, with fakes | Constellation · `EventPublisher`, `AlertSink`, `AuditTrail` | contract | AC-009-01 | planned |
| S-05 | The use case behind `RetireSatellite`, on the fakes | Constellation · core, `RetireSatellite` | unit | AC-009-01, AC-009-02, AC-009-03, AC-009-04, AC-009-05, AC-009-06, AC-009-07 | planned |
| S-06 | The real adapters, through the same contract suites | Constellation · `adapters/outbound/`: ConstellationStore, TelemetryCommandAdapter | integration | AC-009-01 | blocked |
| S-07 | The wiring, and every criterion end to end | Constellation · composition | acceptance | AC-009-01, AC-009-02, AC-009-03, AC-009-04, AC-009-05, AC-009-06, AC-009-07 | blocked |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 The domain: Satellite, Manoeuvre, Orbita"]
  S02["S-02 The keeping ports, with in-memory fakes "]
  S03["S-03 The driven ports to other hexagons and o"]
  S04["S-04 The shared mechanism ports, with fakes"]
  S05["S-05 The use case behind `RetireSatellite`, o"]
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

No pattern is needed: plain code: the retirement is a few ordered commands.

## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** comments that restate the code; here, the reason behind each rule (RULE-016) would be lost.
**Where it applies:** every step that writes code.
**Source:** as recorded in `plugin/reference/practices/README.md` (Software Sustainability Institute, "Writing readable source code"); not re-opened in this run, which had no web access.
**Trade-off:** a little more writing for each decision.

## The steps

### S-01 The domain: Satellite, Manoeuvre, OrbitalSlot and their rules

**Why:** The rules (RULE-016, RULE-010) live in the aggregates and call nothing, so they are the cheapest place to start and everything else leans on them.

**Where it sits:** Constellation · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write Satellite in `constellation/domain/` with the operations on the design class diagram: retire.
2. Write Manoeuvre in `constellation/domain/` with the operations on the design class diagram: planDisposal.
3. Write OrbitalSlot in `constellation/domain/` with the operations on the design class diagram: release.
4. Make each refused move a refusal that changes nothing and gives the operators' words from the feature file.

**Test level:** unit: the core, with no ports real.

**Check it:** Unit tests for each move and each refusal; AC-009-02 pass at unit level.

**You should see:** Every allowed move changes the state; every refused move leaves it as it was and returns the exact message.

**If it does not work:** A refusal that changes state first and then fails: test that the state is unchanged after each refusal.

**Commit:**

```text
feat(UC-009): the domain: Satellite, Manoeuvre, OrbitalSlot and their rules

Refs: UC-009, AC-009-02
```

**Next:** S-02, The keeping ports, with in-memory fakes and their contract suite.

### S-02 The keeping ports, with in-memory fakes and their contract suite

**Why:** The use case saves and finds its aggregates through these ports; it comes after them because it calls them (mechanism: keeping).

**Where it sits:** Constellation · `Satellites`, `OrbitalSlots`, `Manoeuvres`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `Satellites` in `constellation/ports/` with find(id), save(satellite).
2. Declare `OrbitalSlots` in `constellation/ports/` with save(slot).
3. Declare `Manoeuvres` in `constellation/ports/` with save(manoeuvre).
4. Write one in-memory fake per port and one contract suite each fake must pass: save then find returns the same aggregate; a save is one transaction.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** The contract suites pass against the fakes; AC-009-01 can be set up from them.

**You should see:** Green contract tests for each keeping port.

**If it does not work:** A fake that is kinder than a real store (never fails, never conflicts): add a conflict case to the suite.

**Commit:**

```text
feat(UC-009): the keeping ports, with in-memory fakes and their contract suite

Refs: UC-009, AC-009-01
```

**Next:** S-03, The driven ports to other hexagons and outside systems, with fakes.

### S-03 The driven ports to other hexagons and outside systems, with fakes

**Why:** The flow reaches other hexagons and outside systems only through these ports; fakes let the use case be tested before any real adapter exists.

**Where it sits:** Constellation · `NoticePublisher`, `SatelliteLink`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `NoticePublisher` (publish(notice)) with a fake that records each call.
2. Declare `SatelliteLink` (command(satellite, telecommand)) with a fake that records each call and can be told to fail.
3. Write a contract suite per port; the real adapter runs the same suite later.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** Each contract suite passes against its fake.

**You should see:** Green contract tests; each fake can play the failure cases the extensions need.

**If it does not work:** A contract that only covers success: give each port its failure case from the extensions.

**Commit:**

```text
feat(UC-009): the driven ports to other hexagons and outside systems, with fakes

Refs: UC-009, AC-009-01, AC-009-02, AC-009-03
```

**Next:** S-04, The shared mechanism ports, with fakes.

### S-04 The shared mechanism ports, with fakes

**Why:** Alerts, the audit trail, events and the clock are decided once on the hexagons page; this use case uses them through their ports.

**Where it sits:** Constellation · `EventPublisher`, `AlertSink`, `AuditTrail`. It reaches another hexagon only through a declared port.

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
feat(UC-009): the shared mechanism ports, with fakes

Refs: UC-009, AC-009-01
```

**Next:** S-05, The use case behind `RetireSatellite`, on the fakes.

### S-05 The use case behind `RetireSatellite`, on the fakes

**Why:** RetireSatelliteService carries the main scenario and every extension; with every port faked, each criterion can be run as a fast test.

**Where it sits:** Constellation · core, `RetireSatellite`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write RetireSatelliteService implementing `RetireSatellite`: retireSatellite, commandDisposal, confirmPassivated.
2. Follow the design sequence diagram: the core calls only ports, never an adapter.
3. Write one test per criterion in the feature file, through the driving port, on the fakes.
4. Name the use case in the code (`Realises UC-009`).

**Test level:** unit: the core, with no ports real.

**Check it:** Every criterion, AC-009-01 to AC-009-07, passes at unit level on the fakes.

**You should see:** The whole feature file runs green in seconds.

**If it does not work:** A test that reaches into the domain object instead of going through the port: go through the port.

**Commit:**

```text
feat(UC-009): the use case behind `RetireSatellite`, on the fakes

Refs: UC-009, AC-009-01, AC-009-02, AC-009-03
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
feat(UC-009): the real adapters, through the same contract suites

Refs: UC-009, AC-009-01
```

**Next:** S-07, The wiring, and every criterion end to end.

### S-07 The wiring, and every criterion end to end

**Why:** At criticality C4 every criterion needs an acceptance test (integrity.py).

**Where it sits:** Constellation · composition. It reaches another hexagon only through a declared port.

**What we do:**

1. Wire the real adapters in the composition root.
2. Run the feature file as acceptance tests against the wired hexagon.

**Test level:** acceptance: each criterion, as C4 needs.

**Check it:** AC-009-01 to AC-009-07 pass at acceptance level; `integrity.py --tests` shows them proved.

**You should see:** The feature file green end to end.

**If it does not work:** A criterion that passes on fakes but not wired: compare the adapter with its contract suite first.

**Commit:**

```text
feat(UC-009): the wiring, and every criterion end to end

Refs: UC-009, AC-009-01, AC-009-02, AC-009-03
```

**Next:** the log, then `/vbench:verify`.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-009 and its criteria, once approved (still draft) |
| D2 Structure | the Constellation hexagon; its aggregates and ports are on the hexagons page |
| D3 Design | the Design section and diagrams of [the use case](README.md) |
| D4 Code | S-05 and earlier: behind `RetireSatellite`, naming UC-009 |
| D5 Unit and integration | S-01 to S-06 |
| D6 System | S-07 |
| D7 Static | lint, types and the whole suite, before each commit |
| D8 Trace | `check.py`, `coverage.py UC-009` and `integrity.py --tests` |

## Findings and references

None yet. The research helper was not run: this run had no web access.

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-009 on this plan? | yes | not asked: nobody could answer; left for the user |
| 2026-12-25 | Approve this plan? | yes | not asked: the plan stays proposed |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-06 blocked`, 2026-12-25. Waits for the technology choices still open on the hexagons page (store, broker, the adapters marked "not chosen"); `/vbench:adr` can unblock it, with the user.
- `S-07 blocked`, 2026-12-25. Waits for the technology choices still open on the hexagons page (store, broker, and the real adapters of S-06); `/vbench:adr` can unblock it, with the user.
