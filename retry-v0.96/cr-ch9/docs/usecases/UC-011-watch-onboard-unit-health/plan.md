# Plan: UC-011 Watch onboard units' health

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-011-watch-onboard-unit-health` (lower case), made once the plan is approved.
**Proves:** AC-011-01, AC-011-02, AC-011-03, AC-011-04, AC-011-05, AC-011-06, AC-011-07, AC-011-08 (from [UC-011.feature](UC-011.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the
bottom are kept as you go, with the same step IDs.

## What we are building, and why

Every monitored unit on a running train is read, an out-of-range reading is alarmed in the cab and to the dispatcher at once, and a likely failure before the journey's end is foreseen with the nearest depot. It realises FR-031, FR-032, FR-033, FR-034, FR-035, NFR-006 for REQ-007, REQ-008; see [the use case](README.md).

Before writing the steps: nothing here can be dropped or combined with another use case; the hexagon has no code yet,
so nothing is reused. Each fake adapter is shared by every plan that calls the same port, so a port's step is skipped
in a later plan once an earlier plan has made it.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-007, REQ-008. They are still draft (no one could approve them in this run).
- The use cases it needs are done, from its `needs:` line: UC-004.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **not yet**. Every real adapter of this plan is in Choices still open on
  [the hexagons page](../../architecture/hexagons.md); steps S-08, S-09, S-10, S-11, S-12, S-13, S-14 are blocked until their `/vbench:adr` is accepted.
- The `train-health` service does not exist yet. It is scaffolded with its stack's skill (`/vbench:service`) before
  S-01, once the stack is chosen: no stack is named in `vbench.yaml` (assumed: chosen with `/vbench:adr` first). What the
  scaffold brings, and what this slice leaves out, is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: MonitoredUnit's safe ranges and status, and FailurePredictor from the last maintenance (RULE-010) | train-health · core | unit | AC-011-01, AC-011-02 | planned |
| S-02 | The driven port `health.UnitStore`, its fake adapter and its contract suite | train-health · `health.UnitStore` | contract | AC-011-01, AC-011-05, AC-011-06 | planned |
| S-03 | The driven port `planning.Routes`, its fake adapter and its contract suite | planning · `planning.Routes` | contract | AC-011-04, AC-011-05, AC-011-06 | planned |
| S-04 | The driven port `health.Cab`, its fake adapter and its contract suite | train-health · `health.Cab` | contract | AC-011-01, AC-011-02, AC-011-03, AC-011-07 | planned |
| S-05 | The driven port `health.Events`, its fake adapter and its contract suite | train-health · `health.Events` | contract | AC-011-05 | planned |
| S-06 | The use case `WatchHealthService` behind `health.ReportReading`, `health.Predict`, on the fakes | train-health · core, `health.ReportReading`, `health.Predict` | unit | AC-011-01, AC-011-02, AC-011-03, AC-011-04, AC-011-05, AC-011-06, AC-011-07 | planned |
| S-07 | Each criterion through the driving port, on the fakes | train-health · composition (fakes) | acceptance | AC-011-01, AC-011-02, AC-011-03, AC-011-04, AC-011-05, AC-011-06, AC-011-07 | planned |
| S-08 | The real adapter `store` (outbound) for `health.UnitStore` | train-health · `adapters/outbound/store` | integration | AC-011-01, AC-011-05, AC-011-06 | blocked |
| S-09 | The real adapter `planning-client` (outbound) for `planning.Routes` | planning · `adapters/outbound/planning-client` | integration | AC-011-04, AC-011-05, AC-011-06 | blocked |
| S-10 | The real adapter `onboard-link` (outbound) for `health.Cab` | train-health · `adapters/outbound/onboard-link` | integration | AC-011-01, AC-011-02, AC-011-03, AC-011-07 | blocked |
| S-11 | The real adapter `messaging` (outbound) for `health.Events` | train-health · `adapters/outbound/messaging` | integration | AC-011-05 | blocked |
| S-12 | The real adapter `onboard-link` (inbound) for `health.ReportReading` | train-health · `adapters/inbound/onboard-link` | integration | AC-011-01, AC-011-02, AC-011-03, AC-011-04 | blocked |
| S-13 | The real adapter `messaging` (inbound) for `health.Predict` | train-health · `adapters/inbound/messaging` | integration | AC-011-04, AC-011-06 | blocked |
| S-14 | The wiring in the composition root, and each criterion end to end on the real adapters | train-health · composition | system | AC-011-01, AC-011-02, AC-011-03, AC-011-04, AC-011-05, AC-011-06, AC-011-07, AC-011-08 | blocked |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, an adapter folder for a real adapter, `composition` for the wiring.

## The picture

The arrows say what must come first; the grey steps wait for a technology decision.

```mermaid
flowchart TD
  S01["S-01 domain"] --> S02["S-02 The driven port health.UnitStore, its "]
  S01["S-01 domain"] --> S03["S-03 The driven port planning.Routes, its f"]
  S01["S-01 domain"] --> S04["S-04 The driven port health.Cab, its fake a"]
  S01["S-01 domain"] --> S05["S-05 The driven port health.Events, its fak"]
  S02 --> S06["S-06 use case on fakes"]
  S03 --> S06["S-06 use case on fakes"]
  S04 --> S06["S-06 use case on fakes"]
  S05 --> S06["S-06 use case on fakes"]
  S06 --> S07["S-07 acceptance on fakes"]
  S07 --> S08["S-08 store"]
  S08 --> S14
  S07 --> S09["S-09 planning-client"]
  S09 --> S14
  S07 --> S10["S-10 onboard-link"]
  S10 --> S14
  S07 --> S11["S-11 messaging"]
  S11 --> S14
  S07 --> S12["S-12 onboard-link"]
  S12 --> S14
  S07 --> S13["S-13 messaging"]
  S13 --> S14
  S14["S-14 wiring, end to end"]
  classDef blocked fill:#eee,stroke:#999,color:#666
  class S08,S09,S10,S11,S12,S13,S14 blocked
```

## Patterns we use

### Strategy

**Pattern:** Strategy
**Problem:** the failure model is not known yet and will be replaced as data grows (OPEN-014)
**Candidates:** one fixed formula in the service
**Chosen:** Strategy: `FailurePredictor` behind an interface, one implementation per model
**Look out for:** a model chosen at run time by a flag nobody owns; keep one in use at a time

```mermaid
flowchart LR
  Svc["service"] --> FP["FailurePredictor"]
  FP --> M1["model A"]
  FP --> M2["model B"]
```

### Publisher-Subscriber

**Pattern:** Publisher-Subscriber
**Problem:** a change must reach several services (protection, displays, health, interchange) without the publisher waiting for them
**Candidates:** direct calls from the publisher to each reader, which couples it to every reader
**Chosen:** Publisher-Subscriber over the messaging adapter, with an idempotent consumer on each side
**Look out for:** an event lost between the save and the publish: publish only after the commit, and repeat safely

```mermaid
flowchart LR
  Pub["publisher"] --> Topic["topic"]
  Topic --> S1["subscriber A"]
  Topic --> S2["subscriber B"]
```


## Practices we follow

### One convention, enforced by tools

**Practice:** the project's style and naming rules are written down and checked by a formatter or linter before each commit
**Bad practice it prevents:** style drift across seven services built by different people, and arguments about style in review
**Where it applies:** every planned step, S-01, S-02, S-03, S-04, S-05, S-06, S-07
**Source:** Software Sustainability Institute, "Writing readable source code", https://www.software.ac.uk/guide/writing-readable-source-code, as recorded in VBench's practices library (read 2026-12-08); not opened again in this run, which had no web access. Quote: "The golden rule is to be consistent"
**Trade-off:** the tool's rules apply even where we would have chosen otherwise

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does
**Bad practice it prevents:** safety decisions (a margin, a fail-safe default, a refused move) whose reason is lost, so a later change undoes them
**Where it applies:** every planned step, S-01, S-02, S-03, S-04, S-05, S-06, S-07
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", as recorded in VBench's practices library (read 2026-12-08); not opened again in this run. Quote: "Why certain design or implementation decisions were adopted"
**Trade-off:** a little more writing for each decision; each such comment names its RULE- or OPEN- ID

## The steps

### S-01 The domain: MonitoredUnit's safe ranges and status, and FailurePredictor from the last maintenance (RULE-010)

**Why:** The rules are the part most likely to be wrong and the cheapest to test: they call nothing, so they come first.

**Where it sits:** train-health · core. It calls no port.

**What we do:**

1. Write a failing unit test in `tests/unit/` for each criterion this step proves, against `MonitoredUnit`, `FailurePredictor` alone, with no port.
2. Make it pass with the smallest code in the hexagon's core, naming the RULE- it guards in a comment that says why.
3. Refactor: each refused move returns `Refused(code, message)` with the code and words from the concept's lifecycle table.

**Test level:** unit, because the core calls nothing and its rules are tested alone.

**Check it:** AC-011-01, AC-011-02.

**You should see:** each test green, and a refused move answering with the exact words the criterion quotes.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-011): the domain: monitoredunit's safe ranges and status, and fail

What was missing: the domain: monitoredunit's safe ranges and status, and failurepredictor from th. Now it is tested.

Refs: UC-011, AC-011-01, AC-011-02
```

**Next:** S-02, The driven port `health.UnitStore`, its fake adapter and its contract .

### S-02 The driven port `health.UnitStore`, its fake adapter and its contract suite

**Why:** The use case calls `health.UnitStore`, so the port and a trustworthy fake must exist before it.

**Where it sits:** train-health · port `health.UnitStore` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `health.UnitStore` in `train-health/ports/` with `find(unitId)`, `readingsSince(unitId, time)`, `save(unit)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-011-01, AC-011-05, AC-011-06.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-011): the driven port `health.unitstore`, its fake adapter and its

What was missing: the driven port `health.unitstore`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-011, AC-011-01, AC-011-05, AC-011-06
```

**Next:** S-03, The driven port `planning.Routes`, its fake adapter and its contract s.

### S-03 The driven port `planning.Routes`, its fake adapter and its contract suite

**Why:** The use case calls `planning.Routes`, so the port and a trustworthy fake must exist before it.

**Where it sits:** planning · port `planning.Routes` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `planning.Routes` in `planning/ports/` with `activeRoute(trainId)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-011-04, AC-011-05, AC-011-06.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-011): the driven port `planning.routes`, its fake adapter and its 

What was missing: the driven port `planning.routes`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-011, AC-011-04, AC-011-05, AC-011-06
```

**Next:** S-04, The driven port `health.Cab`, its fake adapter and its contract suite.

### S-04 The driven port `health.Cab`, its fake adapter and its contract suite

**Why:** The use case calls `health.Cab`, so the port and a trustworthy fake must exist before it. The real one talks to Onboard computer.

**Where it sits:** train-health · port `health.Cab` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `health.Cab` in `train-health/ports/` with `alarm(trainId, unitId, reading)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-011-01, AC-011-02, AC-011-03, AC-011-07.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-011): the driven port `health.cab`, its fake adapter and its contr

What was missing: the driven port `health.cab`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-011, AC-011-01, AC-011-02, AC-011-03, AC-011-07
```

**Next:** S-05, The driven port `health.Events`, its fake adapter and its contract sui.

### S-05 The driven port `health.Events`, its fake adapter and its contract suite

**Why:** The use case calls `health.Events`, so the port and a trustworthy fake must exist before it.

**Where it sits:** train-health · port `health.Events` (event). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `health.Events` in `train-health/ports/` with `publish(event)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-011-05.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-011): the driven port `health.events`, its fake adapter and its co

What was missing: the driven port `health.events`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-011, AC-011-05
```

**Next:** S-06, The use case `WatchHealthService` behind `health.ReportReading`, `heal.

### S-06 The use case `WatchHealthService` behind `health.ReportReading`, `health.Predict`, on the fakes

**Why:** It calls the ports made before, so it comes after them; on fakes, each criterion runs in milliseconds.

**Where it sits:** train-health · core, behind `health.ReportReading`, `health.Predict`.

**What we do:**

1. Write a failing unit test per criterion in `tests/unit/`, calling `WatchHealthService` with the fakes from the steps before.
2. Make it pass: the service only orchestrates; each decision stays in the domain.
3. Name the use case in the service's docstring: `Realises UC-011`.

**Test level:** unit, because the use case is core code tested on fakes.

**Check it:** AC-011-01, AC-011-02, AC-011-03, AC-011-04, AC-011-05, AC-011-06, AC-011-07.

**You should see:** each criterion's test green on the fakes, with the refusals and the events the criteria name.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-011): the use case `watchhealthservice` behind `health.reportreadi

What was missing: the use case `watchhealthservice` behind `health.reportreading`, `health.predict. Now it is tested.

Refs: UC-011, AC-011-01, AC-011-02, AC-011-03, AC-011-04
```

**Next:** S-07, Each criterion through the driving port, on the fakes.

### S-07 Each criterion through the driving port, on the fakes

**Why:** It proves each criterion as the person would see it, before any technology is chosen.

**Where it sits:** train-health · composition with the fake adapters.

**What we do:**

1. Write one test per criterion in `tests/acceptance/`, in the words of [UC-011.feature](UC-011.feature), that drives the driving port.
2. Wire the fakes in a test composition root; no real adapter yet.
3. Run the whole suite.

**Test level:** acceptance, because each test is a criterion.

**Check it:** AC-011-01, AC-011-02, AC-011-03, AC-011-04, AC-011-05, AC-011-06, AC-011-07.

**You should see:** every scenario of the feature file green, but for the timing and accuracy ones left to the system step.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-011): each criterion through the driving port, on the fakes

What was missing: each criterion through the driving port, on the fakes. Now it is tested.

Refs: UC-011, AC-011-01, AC-011-02, AC-011-03, AC-011-04
```

**Next:** S-08, The real adapter `store` (outbound) for `health.UnitStore`.

### S-08 The real adapter `store` (outbound) for `health.UnitStore`

**Blocked.** The technology of `store` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** train-health · adapter `adapters/outbound/store`. It implements `health.UnitStore` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-011-01, AC-011-05, AC-011-06.

**Next:** S-09, The real adapter `planning-client` (outbound) for `planning.Routes`.

### S-09 The real adapter `planning-client` (outbound) for `planning.Routes`

**Blocked.** The technology of `planning-client` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** planning · adapter `adapters/outbound/planning-client`. It implements `planning.Routes` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-011-04, AC-011-05, AC-011-06.

**Next:** S-10, The real adapter `onboard-link` (outbound) for `health.Cab`.

### S-10 The real adapter `onboard-link` (outbound) for `health.Cab`

**Blocked.** The technology of `onboard-link` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-005. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** train-health · adapter `adapters/outbound/onboard-link`. It implements `health.Cab` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-011-01, AC-011-02, AC-011-03, AC-011-07.

**Next:** S-11, The real adapter `messaging` (outbound) for `health.Events`.

### S-11 The real adapter `messaging` (outbound) for `health.Events`

**Blocked.** The technology of `messaging` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** train-health · adapter `adapters/outbound/messaging`. It implements `health.Events` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-011-05.

**Next:** S-12, The real adapter `onboard-link` (inbound) for `health.ReportReading`.

### S-12 The real adapter `onboard-link` (inbound) for `health.ReportReading`

**Blocked.** The technology of `onboard-link` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-005. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** train-health · adapter `adapters/inbound/onboard-link`. It implements `health.ReportReading` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-011-01, AC-011-02, AC-011-03, AC-011-04.

**Next:** S-13, The real adapter `messaging` (inbound) for `health.Predict`.

### S-13 The real adapter `messaging` (inbound) for `health.Predict`

**Blocked.** The technology of `messaging` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** train-health · adapter `adapters/inbound/messaging`. It implements `health.Predict` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-011-04, AC-011-06.

**Next:** S-14, The wiring in the composition root, and each criterion end to end on t.

### S-14 The wiring in the composition root, and each criterion end to end on the real adapters

**Blocked** until every real adapter step of this plan is done. The timing and accuracy criteria (AC-011-08) are proved only here, on the real parts and the test rig.

**Where it sits:** train-health · composition root, which picks the real adapters for each port.

**Test level:** system, because the criteria must hold with the real adapters and the standby node in place.

**Check it, once unblocked:** AC-011-01, AC-011-02, AC-011-03, AC-011-04, AC-011-05, AC-011-06, AC-011-07, AC-011-08, each by a test in `tests/e2e` named with its ID.

**Next:** the log, then `/vbench:verify`.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done
only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-011 and its criteria approved by a person: **open**, they are draft |
| D2 Structure | the `train-health` hexagon; its ports are on [the hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its four diagrams in [diagrams/](diagrams/) |
| D4 Code | S-06: behind `health.ReportReading`, `health.Predict`, the service naming `Realises UC-011` |
| D5 Unit and integration | S-01, S-02, S-03, S-04, S-05, S-06, S-08, S-09, S-10, S-11, S-12, S-13 |
| D6 System | S-14 (blocked), with S-07 on the fakes before it |
| D7 Static | lint, types and the whole suite green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-14 |

## Findings and references

None yet. The research helper was not run: no web searches were approved in this run (assumed: no). Further reading
by step is added when it is.

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval. No one could be
asked during this run.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Record the open adapter technologies with /vbench:adr before building? | yes, before the blocked steps | assumed: later; the blocked steps wait |
| 2026-12-25 | Run the research helper for findings and references? | yes | assumed: no, no web searches approved |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-011 on this plan? | yes | not asked: no one to answer; left as proposed |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-08 blocked`, 2026-12-25. Why: the technology of `store` is in Choices still open, waiting for OPEN-004.
- `S-09 blocked`, 2026-12-25. Why: the technology of `planning-client` is in Choices still open, waiting for OPEN-004.
- `S-10 blocked`, 2026-12-25. Why: the technology of `onboard-link` is in Choices still open, waiting for OPEN-005.
- `S-11 blocked`, 2026-12-25. Why: the technology of `messaging` is in Choices still open, waiting for OPEN-004.
- `S-12 blocked`, 2026-12-25. Why: the technology of `onboard-link` is in Choices still open, waiting for OPEN-005.
- `S-13 blocked`, 2026-12-25. Why: the technology of `messaging` is in Choices still open, waiting for OPEN-004.
- `S-14 blocked`, 2026-12-25. Why: it needs the real adapters of the blocked steps before it.
