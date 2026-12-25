# Plan: UC-012 Record maintenance on a train

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-012-record-maintenance` (lower case), made once the plan is approved.
**Proves:** AC-012-01, AC-012-02, AC-012-03, AC-012-04, AC-012-05, AC-012-06, AC-012-07, AC-012-08 (from [UC-012.feature](UC-012.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the
bottom are kept as you go, with the same step IDs.

## What we are building, and why

The maintenance done on a train's unit is on record, never altered, correctable by a later record, and the train's history shows it with its alarms. It realises FR-036, FR-037, FR-038, NFR-018 for REQ-009; see [the use case](README.md).

Before writing the steps: nothing here can be dropped or combined with another use case; the hexagon has no code yet,
so nothing is reused. Each fake adapter is shared by every plan that calls the same port, so a port's step is skipped
in a later plan once an earlier plan has made it.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-009. They are still draft (no one could approve them in this run).
- The use cases it needs are done, from its `needs:` line: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **not yet**. Every real adapter of this plan is in Choices still open on
  [the hexagons page](../../architecture/hexagons.md); steps S-08, S-09, S-10, S-11, S-12 are blocked until their `/vbench:adr` is accepted.
- The `train-health` service does not exist yet. It is scaffolded with its stack's skill (`/vbench:service`) before
  S-01, once the stack is chosen: no stack is named in `vbench.yaml` (assumed: chosen with `/vbench:adr` first). What the
  scaffold brings, and what this slice leaves out, is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: MaintenanceRecord, append only with corrections (RULE-009), and MonitoredUnit's return to Normal | train-health · core | unit | AC-012-06, AC-012-08 | planned |
| S-02 | The driven port `health.RecordStore`, its fake adapter and its contract suite | train-health · `health.RecordStore` | contract | AC-012-01, AC-012-02, AC-012-03, AC-012-04 | planned |
| S-03 | The driven port `health.UnitStore`, its fake adapter and its contract suite | train-health · `health.UnitStore` | contract | AC-012-01, AC-012-02, AC-012-03, AC-012-04 | planned |
| S-04 | The driven port `health.Events`, its fake adapter and its contract suite | train-health · `health.Events` | contract | AC-012-02 | planned |
| S-05 | The driven port `Clock`, its fake adapter and its contract suite | train-health · `Clock` | contract | AC-012-02 | planned |
| S-06 | The use case `RecordMaintenanceService` behind `health.RecordMaintenance`, `health.History`, on the fakes | train-health · core, `health.RecordMaintenance`, `health.History` | unit | AC-012-01, AC-012-02, AC-012-03, AC-012-04, AC-012-05, AC-012-06, AC-012-07, AC-012-08 | planned |
| S-07 | Each criterion through the driving port, on the fakes | train-health · composition (fakes) | acceptance | AC-012-01, AC-012-02, AC-012-03, AC-012-04, AC-012-05, AC-012-06, AC-012-07, AC-012-08 | planned |
| S-08 | The real adapter `store` (outbound) for `health.RecordStore`, `health.UnitStore` | train-health · `adapters/outbound/store` | integration | AC-012-01, AC-012-02, AC-012-03, AC-012-04 | blocked |
| S-09 | The real adapter `messaging` (outbound) for `health.Events` | train-health · `adapters/outbound/messaging` | integration | AC-012-02 | blocked |
| S-10 | The real adapter `gps-time` (outbound) for `Clock` | train-health · `adapters/outbound/gps-time` | integration | AC-012-02 | blocked |
| S-11 | The real adapter `console/maintenance` (inbound) for `health.RecordMaintenance`, `health.History` | train-health · `adapters/inbound/console/maintenance` | integration | AC-012-01, AC-012-02, AC-012-03 | blocked |
| S-12 | The wiring in the composition root, and each criterion end to end on the real adapters | train-health · composition | system | AC-012-01, AC-012-02, AC-012-03, AC-012-04, AC-012-05, AC-012-06, AC-012-07, AC-012-08 | blocked |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, an adapter folder for a real adapter, `composition` for the wiring.

## The picture

The arrows say what must come first; the grey steps wait for a technology decision.

```mermaid
flowchart TD
  S01["S-01 domain"] --> S02["S-02 The driven port health.RecordStore, it"]
  S01["S-01 domain"] --> S03["S-03 The driven port health.UnitStore, its "]
  S01["S-01 domain"] --> S04["S-04 The driven port health.Events, its fak"]
  S01["S-01 domain"] --> S05["S-05 The driven port Clock, its fake adapte"]
  S02 --> S06["S-06 use case on fakes"]
  S03 --> S06["S-06 use case on fakes"]
  S04 --> S06["S-06 use case on fakes"]
  S05 --> S06["S-06 use case on fakes"]
  S06 --> S07["S-07 acceptance on fakes"]
  S07 --> S08["S-08 store"]
  S08 --> S12
  S07 --> S09["S-09 messaging"]
  S09 --> S12
  S07 --> S10["S-10 gps-time"]
  S10 --> S12
  S07 --> S11["S-11 console/maintenance"]
  S11 --> S12
  S12["S-12 wiring, end to end"]
  classDef blocked fill:#eee,stroke:#999,color:#666
  class S08,S09,S10,S11,S12 blocked
```

## Patterns we use

None is needed: the use case is one aggregate's guarded move behind one port, and plain code says it best.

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

### S-01 The domain: MaintenanceRecord, append only with corrections (RULE-009), and MonitoredUnit's return to Normal

**Why:** The rules are the part most likely to be wrong and the cheapest to test: they call nothing, so they come first.

**Where it sits:** train-health · core. It calls no port.

**What we do:**

1. Write a failing unit test in `tests/unit/` for each criterion this step proves, against `MaintenanceRecord`, `MonitoredUnit` alone, with no port.
2. Make it pass with the smallest code in the hexagon's core, naming the RULE- it guards in a comment that says why.
3. Refactor: each refused move returns `Refused(code, message)` with the code and words from the concept's lifecycle table.

**Test level:** unit, because the core calls nothing and its rules are tested alone.

**Check it:** AC-012-06, AC-012-08.

**You should see:** each test green, and a refused move answering with the exact words the criterion quotes.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-012): the domain: maintenancerecord, append only with corrections 

What was missing: the domain: maintenancerecord, append only with corrections (rule-009), and moni. Now it is tested.

Refs: UC-012, AC-012-06, AC-012-08
```

**Next:** S-02, The driven port `health.RecordStore`, its fake adapter and its contrac.

### S-02 The driven port `health.RecordStore`, its fake adapter and its contract suite

**Why:** The use case calls `health.RecordStore`, so the port and a trustworthy fake must exist before it.

**Where it sits:** train-health · port `health.RecordStore` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `health.RecordStore` in `train-health/ports/` with `forTrain(trainId)`, `find(recordId)`, `add(record)`, `save(record)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-012-01, AC-012-02, AC-012-03, AC-012-04.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-012): the driven port `health.recordstore`, its fake adapter and i

What was missing: the driven port `health.recordstore`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-012, AC-012-01, AC-012-02, AC-012-03, AC-012-04
```

**Next:** S-03, The driven port `health.UnitStore`, its fake adapter and its contract .

### S-03 The driven port `health.UnitStore`, its fake adapter and its contract suite

**Why:** The use case calls `health.UnitStore`, so the port and a trustworthy fake must exist before it.

**Where it sits:** train-health · port `health.UnitStore` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `health.UnitStore` in `train-health/ports/` with `find(unitId)`, `save(unit)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-012-01, AC-012-02, AC-012-03, AC-012-04.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-012): the driven port `health.unitstore`, its fake adapter and its

What was missing: the driven port `health.unitstore`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-012, AC-012-01, AC-012-02, AC-012-03, AC-012-04
```

**Next:** S-04, The driven port `health.Events`, its fake adapter and its contract sui.

### S-04 The driven port `health.Events`, its fake adapter and its contract suite

**Why:** The use case calls `health.Events`, so the port and a trustworthy fake must exist before it.

**Where it sits:** train-health · port `health.Events` (event). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `health.Events` in `train-health/ports/` with `publish(event)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-012-02.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-012): the driven port `health.events`, its fake adapter and its co

What was missing: the driven port `health.events`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-012, AC-012-02
```

**Next:** S-05, The driven port `Clock`, its fake adapter and its contract suite.

### S-05 The driven port `Clock`, its fake adapter and its contract suite

**Why:** The use case calls `Clock`, so the port and a trustworthy fake must exist before it.

**Where it sits:** train-health · port `Clock` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `Clock` in `train-health/ports/` with `now()`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-012-02.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-012): the driven port `clock`, its fake adapter and its contract s

What was missing: the driven port `clock`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-012, AC-012-02
```

**Next:** S-06, The use case `RecordMaintenanceService` behind `health.RecordMaintenan.

### S-06 The use case `RecordMaintenanceService` behind `health.RecordMaintenance`, `health.History`, on the fakes

**Why:** It calls the ports made before, so it comes after them; on fakes, each criterion runs in milliseconds.

**Where it sits:** train-health · core, behind `health.RecordMaintenance`, `health.History`.

**What we do:**

1. Write a failing unit test per criterion in `tests/unit/`, calling `RecordMaintenanceService` with the fakes from the steps before.
2. Make it pass: the service only orchestrates; each decision stays in the domain.
3. Name the use case in the service's docstring: `Realises UC-012`.

**Test level:** unit, because the use case is core code tested on fakes.

**Check it:** AC-012-01, AC-012-02, AC-012-03, AC-012-04, AC-012-05, AC-012-06, AC-012-07, AC-012-08.

**You should see:** each criterion's test green on the fakes, with the refusals and the events the criteria name.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-012): the use case `recordmaintenanceservice` behind `health.recor

What was missing: the use case `recordmaintenanceservice` behind `health.recordmaintenance`, `heal. Now it is tested.

Refs: UC-012, AC-012-01, AC-012-02, AC-012-03, AC-012-04
```

**Next:** S-07, Each criterion through the driving port, on the fakes.

### S-07 Each criterion through the driving port, on the fakes

**Why:** It proves each criterion as the person would see it, before any technology is chosen.

**Where it sits:** train-health · composition with the fake adapters.

**What we do:**

1. Write one test per criterion in `tests/acceptance/`, in the words of [UC-012.feature](UC-012.feature), that drives the driving port.
2. Wire the fakes in a test composition root; no real adapter yet.
3. Run the whole suite.

**Test level:** acceptance, because each test is a criterion.

**Check it:** AC-012-01, AC-012-02, AC-012-03, AC-012-04, AC-012-05, AC-012-06, AC-012-07, AC-012-08.

**You should see:** every scenario of the feature file green, but for the timing and accuracy ones left to the system step.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-012): each criterion through the driving port, on the fakes

What was missing: each criterion through the driving port, on the fakes. Now it is tested.

Refs: UC-012, AC-012-01, AC-012-02, AC-012-03, AC-012-04
```

**Next:** S-08, The real adapter `store` (outbound) for `health.RecordStore`, `health..

### S-08 The real adapter `store` (outbound) for `health.RecordStore`, `health.UnitStore`

**Blocked.** The technology of `store` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** train-health · adapter `adapters/outbound/store`. It implements `health.RecordStore`, `health.UnitStore` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-012-01, AC-012-02, AC-012-03, AC-012-04.

**Next:** S-09, The real adapter `messaging` (outbound) for `health.Events`.

### S-09 The real adapter `messaging` (outbound) for `health.Events`

**Blocked.** The technology of `messaging` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** train-health · adapter `adapters/outbound/messaging`. It implements `health.Events` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-012-02.

**Next:** S-10, The real adapter `gps-time` (outbound) for `Clock`.

### S-10 The real adapter `gps-time` (outbound) for `Clock`

**Blocked.** The technology of `gps-time` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-010. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** train-health · adapter `adapters/outbound/gps-time`. It implements `Clock` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-012-02.

**Next:** S-11, The real adapter `console/maintenance` (inbound) for `health.RecordMai.

### S-11 The real adapter `console/maintenance` (inbound) for `health.RecordMaintenance`, `health.History`

**Blocked.** The technology of `console/maintenance` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for console/*. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** train-health · adapter `adapters/inbound/console/maintenance`. It implements `health.RecordMaintenance`, `health.History` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-012-01, AC-012-02, AC-012-03.

**Next:** S-12, The wiring in the composition root, and each criterion end to end on t.

### S-12 The wiring in the composition root, and each criterion end to end on the real adapters

**Blocked** until every real adapter step of this plan is done.

**Where it sits:** train-health · composition root, which picks the real adapters for each port.

**Test level:** system, because the criteria must hold with the real adapters and the standby node in place.

**Check it, once unblocked:** AC-012-01, AC-012-02, AC-012-03, AC-012-04, AC-012-05, AC-012-06, AC-012-07, AC-012-08, each by a test in `tests/e2e` named with its ID.

**Next:** the log, then `/vbench:verify`.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done
only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-012 and its criteria approved by a person: **open**, they are draft |
| D2 Structure | the `train-health` hexagon; its ports are on [the hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its four diagrams in [diagrams/](diagrams/) |
| D4 Code | S-06: behind `health.RecordMaintenance`, `health.History`, the service naming `Realises UC-012` |
| D5 Unit and integration | S-01, S-02, S-03, S-04, S-05, S-06, S-08, S-09, S-10, S-11 |
| D6 System | S-12 (blocked), with S-07 on the fakes before it |
| D7 Static | lint, types and the whole suite green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-12 |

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
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-012 on this plan? | yes | not asked: no one to answer; left as proposed |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-08 blocked`, 2026-12-25. Why: the technology of `store` is in Choices still open, waiting for OPEN-004.
- `S-09 blocked`, 2026-12-25. Why: the technology of `messaging` is in Choices still open, waiting for OPEN-004.
- `S-10 blocked`, 2026-12-25. Why: the technology of `gps-time` is in Choices still open, waiting for OPEN-010.
- `S-11 blocked`, 2026-12-25. Why: the technology of `console/maintenance` is in Choices still open, waiting for console/*.
- `S-12 blocked`, 2026-12-25. Why: it needs the real adapters of the blocked steps before it.
