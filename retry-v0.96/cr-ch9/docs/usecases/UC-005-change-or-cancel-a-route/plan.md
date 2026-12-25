# Plan: UC-005 Change or cancel a train's route

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-005-change-or-cancel-a-route` (lower case), made once the plan is approved.
**Proves:** AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07 (from [UC-005.feature](UC-005.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the
bottom are kept as you go, with the same step IDs.

## What we are building, and why

A train's remaining route is replaced by a checked new one, acknowledged in the cab, or a route not yet started is cancelled. It realises FR-009, FR-010, FR-018 for REQ-002, REQ-012; see [the use case](README.md).

Before writing the steps: nothing here can be dropped or combined with another use case; the hexagon has no code yet,
so nothing is reused. Each fake adapter is shared by every plan that calls the same port, so a port's step is skipped
in a later plan once an earlier plan has made it.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-002, REQ-012. They are still draft (no one could approve them in this run).
- The use cases it needs are done, from its `needs:` line: UC-004.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **not yet**. Every real adapter of this plan is in Choices still open on
  [the hexagons page](../../architecture/hexagons.md); steps S-08, S-09, S-10, S-11, S-12, S-13, S-14 are blocked until their `/vbench:adr` is accepted.
- The `planning` service does not exist yet. It is scaffolded with its stack's skill (`/vbench:service`) before
  S-01, once the stack is chosen: no stack is named in `vbench.yaml` (assumed: chosen with `/vbench:adr` first). What the
  scaffold brings, and what this slice leaves out, is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: TrainRoute's successor and replacement, cancel only before the train starts | planning · core | unit | AC-005-03, AC-005-05, AC-005-07 | planned |
| S-02 | The driven port `network.Control`, its fake adapter and its contract suite | network · `network.Control` | contract | AC-005-06 | planned |
| S-03 | The driven port `planning.RouteStore`, its fake adapter and its contract suite | planning · `planning.RouteStore` | contract | AC-005-06 | planned |
| S-04 | The driven port `planning.Onboard`, its fake adapter and its contract suite | planning · `planning.Onboard` | contract | AC-005-01, AC-005-02, AC-005-04 | planned |
| S-05 | The driven port `planning.Interlocking`, its fake adapter and its contract suite | planning · `planning.Interlocking` | contract | AC-005-01 | planned |
| S-06 | The use case `RouteTrainService` behind `planning.RouteTrain`, on the fakes | planning · core, `planning.RouteTrain` | unit | AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07 | planned |
| S-07 | Each criterion through the driving port, on the fakes | planning · composition (fakes) | acceptance | AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07 | planned |
| S-08 | The real adapter `network-client` (outbound) for `network.Control` | network · `adapters/outbound/network-client` | integration | AC-005-06 | blocked |
| S-09 | The real adapter `store` (outbound) for `planning.RouteStore` | planning · `adapters/outbound/store` | integration | AC-005-06 | blocked |
| S-10 | The real adapter `onboard-link` (outbound) for `planning.Onboard` | planning · `adapters/outbound/onboard-link` | integration | AC-005-01, AC-005-02, AC-005-04 | blocked |
| S-11 | The real adapter `interlocking-link` (outbound) for `planning.Interlocking` | planning · `adapters/outbound/interlocking-link` | integration | AC-005-01 | blocked |
| S-12 | The real adapter `console/dispatcher` (inbound) for `planning.RouteTrain` | planning · `adapters/inbound/console/dispatcher` | integration | AC-005-01, AC-005-02, AC-005-03 | blocked |
| S-13 | The real adapter `cab/route-ack` (inbound) for `planning.RouteTrain` | planning · `adapters/inbound/cab/route-ack` | integration | AC-005-01, AC-005-02, AC-005-03 | blocked |
| S-14 | The wiring in the composition root, and each criterion end to end on the real adapters | planning · composition | system | AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07 | blocked |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, an adapter folder for a real adapter, `composition` for the wiring.

## The picture

The arrows say what must come first; the grey steps wait for a technology decision.

```mermaid
flowchart TD
  S01["S-01 domain"] --> S02["S-02 The driven port network.Control, its f"]
  S01["S-01 domain"] --> S03["S-03 The driven port planning.RouteStore, i"]
  S01["S-01 domain"] --> S04["S-04 The driven port planning.Onboard, its "]
  S01["S-01 domain"] --> S05["S-05 The driven port planning.Interlocking,"]
  S02 --> S06["S-06 use case on fakes"]
  S03 --> S06["S-06 use case on fakes"]
  S04 --> S06["S-06 use case on fakes"]
  S05 --> S06["S-06 use case on fakes"]
  S06 --> S07["S-07 acceptance on fakes"]
  S07 --> S08["S-08 network-client"]
  S08 --> S14
  S07 --> S09["S-09 store"]
  S09 --> S14
  S07 --> S10["S-10 onboard-link"]
  S10 --> S14
  S07 --> S11["S-11 interlocking-link"]
  S11 --> S14
  S07 --> S12["S-12 console/dispatcher"]
  S12 --> S14
  S07 --> S13["S-13 cab/route-ack"]
  S13 --> S14
  S14["S-14 wiring, end to end"]
  classDef blocked fill:#eee,stroke:#999,color:#666
  class S08,S09,S10,S11,S12,S13,S14 blocked
```

## Patterns we use

### State

**Pattern:** State
**Problem:** what a record may do depends on its state (the lifecycle table), and refused moves must each say why
**Candidates:** if-chains on a status field in each operation; a State object per state
**Chosen:** plain code: one method per move on the aggregate, each guarded by the lifecycle table; State objects only if the moves grow
**Look out for:** a move added in code but not in the lifecycle table: the table is the record

```mermaid
flowchart LR
  Draft --> Next["allowed move"]
  Draft -. refused .-> Why["Refused(code, message)"]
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

### S-01 The domain: TrainRoute's successor and replacement, cancel only before the train starts

**Why:** The rules are the part most likely to be wrong and the cheapest to test: they call nothing, so they come first.

**Where it sits:** planning · core. It calls no port.

**What we do:**

1. Write a failing unit test in `tests/unit/` for each criterion this step proves, against `TrainRoute`, `RouteChecker` alone, with no port.
2. Make it pass with the smallest code in the hexagon's core, naming the RULE- it guards in a comment that says why.
3. Refactor: each refused move returns `Refused(code, message)` with the code and words from the concept's lifecycle table.

**Test level:** unit, because the core calls nothing and its rules are tested alone.

**Check it:** AC-005-03, AC-005-05, AC-005-07.

**You should see:** each test green, and a refused move answering with the exact words the criterion quotes.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): the domain: trainroute's successor and replacement, cancel o

What was missing: the domain: trainroute's successor and replacement, cancel only before the train. Now it is tested.

Refs: UC-005, AC-005-03, AC-005-05, AC-005-07
```

**Next:** S-02, The driven port `network.Control`, its fake adapter and its contract s.

### S-02 The driven port `network.Control`, its fake adapter and its contract suite

**Why:** The use case calls `network.Control`, so the port and a trustworthy fake must exist before it.

**Where it sits:** network · port `network.Control` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `network.Control` in `network/ports/` with `isController(regionId, dispatcher)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-005-06.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): the driven port `network.control`, its fake adapter and its 

What was missing: the driven port `network.control`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-005, AC-005-06
```

**Next:** S-03, The driven port `planning.RouteStore`, its fake adapter and its contra.

### S-03 The driven port `planning.RouteStore`, its fake adapter and its contract suite

**Why:** The use case calls `planning.RouteStore`, so the port and a trustworthy fake must exist before it.

**Where it sits:** planning · port `planning.RouteStore` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `planning.RouteStore` in `planning/ports/` with `find(routeId)`, `claims(sectionIds, window)`, `save(route)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-005-06.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): the driven port `planning.routestore`, its fake adapter and 

What was missing: the driven port `planning.routestore`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-005, AC-005-06
```

**Next:** S-04, The driven port `planning.Onboard`, its fake adapter and its contract .

### S-04 The driven port `planning.Onboard`, its fake adapter and its contract suite

**Why:** The use case calls `planning.Onboard`, so the port and a trustworthy fake must exist before it. The real one talks to Onboard computer.

**Where it sits:** planning · port `planning.Onboard` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `planning.Onboard` in `planning/ports/` with `sendRoute(trainId, route)`, `sendCancel(trainId, routeId)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-005-01, AC-005-02, AC-005-04.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): the driven port `planning.onboard`, its fake adapter and its

What was missing: the driven port `planning.onboard`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-005, AC-005-01, AC-005-02, AC-005-04
```

**Next:** S-05, The driven port `planning.Interlocking`, its fake adapter and its cont.

### S-05 The driven port `planning.Interlocking`, its fake adapter and its contract suite

**Why:** The use case calls `planning.Interlocking`, so the port and a trustworthy fake must exist before it. The real one talks to Interlocking.

**Where it sits:** planning · port `planning.Interlocking` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `planning.Interlocking` in `planning/ports/` with `requestSet(sectionId)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-005-01.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): the driven port `planning.interlocking`, its fake adapter an

What was missing: the driven port `planning.interlocking`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-005, AC-005-01
```

**Next:** S-06, The use case `RouteTrainService` behind `planning.RouteTrain`, on the .

### S-06 The use case `RouteTrainService` behind `planning.RouteTrain`, on the fakes

**Why:** It calls the ports made before, so it comes after them; on fakes, each criterion runs in milliseconds.

**Where it sits:** planning · core, behind `planning.RouteTrain`.

**What we do:**

1. Write a failing unit test per criterion in `tests/unit/`, calling `RouteTrainService` with the fakes from the steps before.
2. Make it pass: the service only orchestrates; each decision stays in the domain.
3. Name the use case in the service's docstring: `Realises UC-005`.

**Test level:** unit, because the use case is core code tested on fakes.

**Check it:** AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07.

**You should see:** each criterion's test green on the fakes, with the refusals and the events the criteria name.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): the use case `routetrainservice` behind `planning.routetrain

What was missing: the use case `routetrainservice` behind `planning.routetrain`, on the fakes. Now it is tested.

Refs: UC-005, AC-005-01, AC-005-02, AC-005-03, AC-005-04
```

**Next:** S-07, Each criterion through the driving port, on the fakes.

### S-07 Each criterion through the driving port, on the fakes

**Why:** It proves each criterion as the person would see it, before any technology is chosen.

**Where it sits:** planning · composition with the fake adapters.

**What we do:**

1. Write one test per criterion in `tests/acceptance/`, in the words of [UC-005.feature](UC-005.feature), that drives the driving port.
2. Wire the fakes in a test composition root; no real adapter yet.
3. Run the whole suite.

**Test level:** acceptance, because each test is a criterion.

**Check it:** AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07.

**You should see:** every scenario of the feature file green, but for the timing and accuracy ones left to the system step.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): each criterion through the driving port, on the fakes

What was missing: each criterion through the driving port, on the fakes. Now it is tested.

Refs: UC-005, AC-005-01, AC-005-02, AC-005-03, AC-005-04
```

**Next:** S-08, The real adapter `network-client` (outbound) for `network.Control`.

### S-08 The real adapter `network-client` (outbound) for `network.Control`

**Blocked.** The technology of `network-client` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** network · adapter `adapters/outbound/network-client`. It implements `network.Control` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-005-06.

**Next:** S-09, The real adapter `store` (outbound) for `planning.RouteStore`.

### S-09 The real adapter `store` (outbound) for `planning.RouteStore`

**Blocked.** The technology of `store` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** planning · adapter `adapters/outbound/store`. It implements `planning.RouteStore` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-005-06.

**Next:** S-10, The real adapter `onboard-link` (outbound) for `planning.Onboard`.

### S-10 The real adapter `onboard-link` (outbound) for `planning.Onboard`

**Blocked.** The technology of `onboard-link` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-005. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** planning · adapter `adapters/outbound/onboard-link`. It implements `planning.Onboard` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-005-01, AC-005-02, AC-005-04.

**Next:** S-11, The real adapter `interlocking-link` (outbound) for `planning.Interloc.

### S-11 The real adapter `interlocking-link` (outbound) for `planning.Interlocking`

**Blocked.** The technology of `interlocking-link` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-003, OPEN-005. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** planning · adapter `adapters/outbound/interlocking-link`. It implements `planning.Interlocking` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-005-01.

**Next:** S-12, The real adapter `console/dispatcher` (inbound) for `planning.RouteTra.

### S-12 The real adapter `console/dispatcher` (inbound) for `planning.RouteTrain`

**Blocked.** The technology of `console/dispatcher` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for console/*. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** planning · adapter `adapters/inbound/console/dispatcher`. It implements `planning.RouteTrain` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-005-01, AC-005-02, AC-005-03.

**Next:** S-13, The real adapter `cab/route-ack` (inbound) for `planning.RouteTrain`.

### S-13 The real adapter `cab/route-ack` (inbound) for `planning.RouteTrain`

**Blocked.** The technology of `cab/route-ack` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-005. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** planning · adapter `adapters/inbound/cab/route-ack`. It implements `planning.RouteTrain` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-005-01, AC-005-02, AC-005-03.

**Next:** S-14, The wiring in the composition root, and each criterion end to end on t.

### S-14 The wiring in the composition root, and each criterion end to end on the real adapters

**Blocked** until every real adapter step of this plan is done.

**Where it sits:** planning · composition root, which picks the real adapters for each port.

**Test level:** system, because the criteria must hold with the real adapters and the standby node in place.

**Check it, once unblocked:** AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07, each by a test in `tests/e2e` named with its ID.

**Next:** the log, then `/vbench:verify`.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done
only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-005 and its criteria approved by a person: **open**, they are draft |
| D2 Structure | the `planning` hexagon; its ports are on [the hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its four diagrams in [diagrams/](diagrams/) |
| D4 Code | S-06: behind `planning.RouteTrain`, the service naming `Realises UC-005` |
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
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-005 on this plan? | yes | not asked: no one to answer; left as proposed |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-08 blocked`, 2026-12-25. Why: the technology of `network-client` is in Choices still open, waiting for OPEN-004.
- `S-09 blocked`, 2026-12-25. Why: the technology of `store` is in Choices still open, waiting for OPEN-004.
- `S-10 blocked`, 2026-12-25. Why: the technology of `onboard-link` is in Choices still open, waiting for OPEN-005.
- `S-11 blocked`, 2026-12-25. Why: the technology of `interlocking-link` is in Choices still open, waiting for OPEN-003, OPEN-005.
- `S-12 blocked`, 2026-12-25. Why: the technology of `console/dispatcher` is in Choices still open, waiting for console/*.
- `S-13 blocked`, 2026-12-25. Why: the technology of `cab/route-ack` is in Choices still open, waiting for OPEN-005.
- `S-14 blocked`, 2026-12-25. Why: it needs the real adapters of the blocked steps before it.
