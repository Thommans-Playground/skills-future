# Plan: UC-002 Watch regional traffic

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-002-watch-regional-traffic` (lower case), made once the plan is approved.
**Proves:** AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09 (from [UC-002.feature](UC-002.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the
bottom are kept as you go, with the same step IDs.

## What we are building, and why

The dispatcher sees, live, every train and every track section in the regions they control, and is told when a train runs off its planned times. It realises FR-014, FR-015, FR-016, NFR-003, NFR-014 for REQ-004; see [the use case](README.md).

Before writing the steps: nothing here can be dropped or combined with another use case; the hexagon has no code yet,
so nothing is reused. Each fake adapter is shared by every plan that calls the same port, so a port's step is skipped
in a later plan once an earlier plan has made it.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-004. They are still draft (no one could approve them in this run).
- The use cases it needs are done, from its `needs:` line: UC-001.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **not yet**. Every real adapter of this plan is in Choices still open on
  [the hexagons page](../../architecture/hexagons.md); steps S-07, S-08, S-09, S-10, S-11 are blocked until their `/vbench:adr` is accepted.
- The `tracking` service does not exist yet. It is scaffolded with its stack's skill (`/vbench:service`) before
  S-01, once the stack is chosen: no stack is named in `vbench.yaml` (assumed: chosen with `/vbench:adr` first). What the
  scaffold brings, and what this slice leaves out, is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: Region's lateness margin and TrainRoute's lateness at a section | tracking · core | unit | AC-002-04, AC-002-05 | planned |
| S-02 | The driven port `network.Control`, its fake adapter and its contract suite | network · `network.Control` | contract | AC-002-01, AC-002-03, AC-002-05 | planned |
| S-03 | The driven port `planning.Routes`, its fake adapter and its contract suite | planning · `planning.Routes` | contract | AC-002-01, AC-002-04, AC-002-07 | planned |
| S-04 | The driven port `tracking.TrainStore`, its fake adapter and its contract suite | tracking · `tracking.TrainStore` | contract | AC-002-02 | planned |
| S-05 | The use case `WatchRegionService` behind `tracking.Positions`, on the fakes | tracking · core, `tracking.Positions` | unit | AC-002-01, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07 | planned |
| S-06 | Each criterion through the driving port, on the fakes | tracking · composition (fakes) | acceptance | AC-002-01, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07 | planned |
| S-07 | The real adapter `network-client` (outbound) for `network.Control` | network · `adapters/outbound/network-client` | integration | AC-002-01, AC-002-03, AC-002-05 | blocked |
| S-08 | The real adapter `planning-client` (outbound) for `planning.Routes` | planning · `adapters/outbound/planning-client` | integration | AC-002-01, AC-002-04, AC-002-07 | blocked |
| S-09 | The real adapter `store` (outbound) for `tracking.TrainStore` | tracking · `adapters/outbound/store` | integration | AC-002-02 | blocked |
| S-10 | The real adapter `console/dispatcher` (inbound) for `tracking.Positions` | tracking · `adapters/inbound/console/dispatcher` | integration | AC-002-01, AC-002-03, AC-002-04 | blocked |
| S-11 | The wiring in the composition root, and each criterion end to end on the real adapters | tracking · composition | system | AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09 | blocked |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, an adapter folder for a real adapter, `composition` for the wiring.

## The picture

The arrows say what must come first; the grey steps wait for a technology decision.

```mermaid
flowchart TD
  S01["S-01 domain"] --> S02["S-02 The driven port network.Control, its f"]
  S01["S-01 domain"] --> S03["S-03 The driven port planning.Routes, its f"]
  S01["S-01 domain"] --> S04["S-04 The driven port tracking.TrainStore, i"]
  S02 --> S05["S-05 use case on fakes"]
  S03 --> S05["S-05 use case on fakes"]
  S04 --> S05["S-05 use case on fakes"]
  S05 --> S06["S-06 acceptance on fakes"]
  S06 --> S07["S-07 network-client"]
  S07 --> S11
  S06 --> S08["S-08 planning-client"]
  S08 --> S11
  S06 --> S09["S-09 store"]
  S09 --> S11
  S06 --> S10["S-10 console/dispatcher"]
  S10 --> S11
  S11["S-11 wiring, end to end"]
  classDef blocked fill:#eee,stroke:#999,color:#666
  class S07,S08,S09,S10,S11 blocked
```

## Patterns we use

### Read Model

**Pattern:** Read Model
**Problem:** the display needs a shape the records do not have (every train with its section, route and lateness at once)
**Candidates:** asking each service on every redraw, which misses the 2-second budget
**Chosen:** Read Model: the console keeps a picture built from events, opened once from the query ports
**Look out for:** a read model that drifts: it must say when it is out of date (UC-002 *a)

```mermaid
flowchart LR
  Events --> RM["display's picture"]
  RM --> Screen["screen"]
```


## Practices we follow

### One convention, enforced by tools

**Practice:** the project's style and naming rules are written down and checked by a formatter or linter before each commit
**Bad practice it prevents:** style drift across seven services built by different people, and arguments about style in review
**Where it applies:** every planned step, S-01, S-02, S-03, S-04, S-05, S-06
**Source:** Software Sustainability Institute, "Writing readable source code", https://www.software.ac.uk/guide/writing-readable-source-code, as recorded in VBench's practices library (read 2026-12-08); not opened again in this run, which had no web access. Quote: "The golden rule is to be consistent"
**Trade-off:** the tool's rules apply even where we would have chosen otherwise

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does
**Bad practice it prevents:** safety decisions (a margin, a fail-safe default, a refused move) whose reason is lost, so a later change undoes them
**Where it applies:** every planned step, S-01, S-02, S-03, S-04, S-05, S-06
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", as recorded in VBench's practices library (read 2026-12-08); not opened again in this run. Quote: "Why certain design or implementation decisions were adopted"
**Trade-off:** a little more writing for each decision; each such comment names its RULE- or OPEN- ID

## The steps

### S-01 The domain: Region's lateness margin and TrainRoute's lateness at a section

**Why:** The rules are the part most likely to be wrong and the cheapest to test: they call nothing, so they come first.

**Where it sits:** tracking · core. It calls no port.

**What we do:**

1. Write a failing unit test in `tests/unit/` for each criterion this step proves, against `Region`, `TrainRoute` alone, with no port.
2. Make it pass with the smallest code in the hexagon's core, naming the RULE- it guards in a comment that says why.
3. Refactor: each refused move returns `Refused(code, message)` with the code and words from the concept's lifecycle table.

**Test level:** unit, because the core calls nothing and its rules are tested alone.

**Check it:** AC-002-04, AC-002-05.

**You should see:** each test green, and a refused move answering with the exact words the criterion quotes.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-002): the domain: region's lateness margin and trainroute's latene

What was missing: the domain: region's lateness margin and trainroute's lateness at a section. Now it is tested.

Refs: UC-002, AC-002-04, AC-002-05
```

**Next:** S-02, The driven port `network.Control`, its fake adapter and its contract s.

### S-02 The driven port `network.Control`, its fake adapter and its contract suite

**Why:** The use case calls `network.Control`, so the port and a trustworthy fake must exist before it.

**Where it sits:** network · port `network.Control` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `network.Control` in `network/ports/` with `controller(regionId)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-002-01, AC-002-03, AC-002-05.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-002): the driven port `network.control`, its fake adapter and its 

What was missing: the driven port `network.control`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-002, AC-002-01, AC-002-03, AC-002-05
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

**Check it:** AC-002-01, AC-002-04, AC-002-07.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-002): the driven port `planning.routes`, its fake adapter and its 

What was missing: the driven port `planning.routes`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-002, AC-002-01, AC-002-04, AC-002-07
```

**Next:** S-04, The driven port `tracking.TrainStore`, its fake adapter and its contra.

### S-04 The driven port `tracking.TrainStore`, its fake adapter and its contract suite

**Why:** The use case calls `tracking.TrainStore`, so the port and a trustworthy fake must exist before it.

**Where it sits:** tracking · port `tracking.TrainStore` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `tracking.TrainStore` in `tracking/ports/` with `inRegion(regionId)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-002-02.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-002): the driven port `tracking.trainstore`, its fake adapter and 

What was missing: the driven port `tracking.trainstore`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-002, AC-002-02
```

**Next:** S-05, The use case `WatchRegionService` behind `tracking.Positions`, on the .

### S-05 The use case `WatchRegionService` behind `tracking.Positions`, on the fakes

**Why:** It calls the ports made before, so it comes after them; on fakes, each criterion runs in milliseconds.

**Where it sits:** tracking · core, behind `tracking.Positions`.

**What we do:**

1. Write a failing unit test per criterion in `tests/unit/`, calling `WatchRegionService` with the fakes from the steps before.
2. Make it pass: the service only orchestrates; each decision stays in the domain.
3. Name the use case in the service's docstring: `Realises UC-002`.

**Test level:** unit, because the use case is core code tested on fakes.

**Check it:** AC-002-01, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07.

**You should see:** each criterion's test green on the fakes, with the refusals and the events the criteria name.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-002): the use case `watchregionservice` behind `tracking.positions

What was missing: the use case `watchregionservice` behind `tracking.positions`, on the fakes. Now it is tested.

Refs: UC-002, AC-002-01, AC-002-03, AC-002-04, AC-002-05
```

**Next:** S-06, Each criterion through the driving port, on the fakes.

### S-06 Each criterion through the driving port, on the fakes

**Why:** It proves each criterion as the person would see it, before any technology is chosen.

**Where it sits:** tracking · composition with the fake adapters.

**What we do:**

1. Write one test per criterion in `tests/acceptance/`, in the words of [UC-002.feature](UC-002.feature), that drives the driving port.
2. Wire the fakes in a test composition root; no real adapter yet.
3. Run the whole suite.

**Test level:** acceptance, because each test is a criterion.

**Check it:** AC-002-01, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07.

**You should see:** every scenario of the feature file green, but for the timing and accuracy ones left to the system step.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-002): each criterion through the driving port, on the fakes

What was missing: each criterion through the driving port, on the fakes. Now it is tested.

Refs: UC-002, AC-002-01, AC-002-03, AC-002-04, AC-002-05
```

**Next:** S-07, The real adapter `network-client` (outbound) for `network.Control`.

### S-07 The real adapter `network-client` (outbound) for `network.Control`

**Blocked.** The technology of `network-client` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** network · adapter `adapters/outbound/network-client`. It implements `network.Control` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-002-01, AC-002-03, AC-002-05.

**Next:** S-08, The real adapter `planning-client` (outbound) for `planning.Routes`.

### S-08 The real adapter `planning-client` (outbound) for `planning.Routes`

**Blocked.** The technology of `planning-client` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** planning · adapter `adapters/outbound/planning-client`. It implements `planning.Routes` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-002-01, AC-002-04, AC-002-07.

**Next:** S-09, The real adapter `store` (outbound) for `tracking.TrainStore`.

### S-09 The real adapter `store` (outbound) for `tracking.TrainStore`

**Blocked.** The technology of `store` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** tracking · adapter `adapters/outbound/store`. It implements `tracking.TrainStore` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-002-02.

**Next:** S-10, The real adapter `console/dispatcher` (inbound) for `tracking.Position.

### S-10 The real adapter `console/dispatcher` (inbound) for `tracking.Positions`

**Blocked.** The technology of `console/dispatcher` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for console/*. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** tracking · adapter `adapters/inbound/console/dispatcher`. It implements `tracking.Positions` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-002-01, AC-002-03, AC-002-04.

**Next:** S-11, The wiring in the composition root, and each criterion end to end on t.

### S-11 The wiring in the composition root, and each criterion end to end on the real adapters

**Blocked** until every real adapter step of this plan is done. The timing and accuracy criteria (AC-002-02, AC-002-08, AC-002-09) are proved only here, on the real parts and the test rig.

**Where it sits:** tracking · composition root, which picks the real adapters for each port.

**Test level:** system, because the criteria must hold with the real adapters and the standby node in place.

**Check it, once unblocked:** AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09, each by a test in `tests/e2e` named with its ID.

**Next:** the log, then `/vbench:verify`.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done
only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-002 and its criteria approved by a person: **open**, they are draft |
| D2 Structure | the `tracking` hexagon; its ports are on [the hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its four diagrams in [diagrams/](diagrams/) |
| D4 Code | S-05: behind `tracking.Positions`, the service naming `Realises UC-002` |
| D5 Unit and integration | S-01, S-02, S-03, S-04, S-05, S-07, S-08, S-09, S-10 |
| D6 System | S-11 (blocked), with S-06 on the fakes before it |
| D7 Static | lint, types and the whole suite green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-11 |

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
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-002 on this plan? | yes | not asked: no one to answer; left as proposed |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-07 blocked`, 2026-12-25. Why: the technology of `network-client` is in Choices still open, waiting for OPEN-004.
- `S-08 blocked`, 2026-12-25. Why: the technology of `planning-client` is in Choices still open, waiting for OPEN-004.
- `S-09 blocked`, 2026-12-25. Why: the technology of `store` is in Choices still open, waiting for OPEN-004.
- `S-10 blocked`, 2026-12-25. Why: the technology of `console/dispatcher` is in Choices still open, waiting for console/*.
- `S-11 blocked`, 2026-12-25. Why: it needs the real adapters of the blocked steps before it.
