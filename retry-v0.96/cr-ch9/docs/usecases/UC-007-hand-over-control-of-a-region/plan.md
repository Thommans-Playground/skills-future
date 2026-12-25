# Plan: UC-007 Hand over control of a region

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-007-hand-over-control-of-a-region` (lower case), made once the plan is approved.
**Proves:** AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07 (from [UC-007.feature](UC-007.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the
bottom are kept as you go, with the same step IDs.

## What we are building, and why

Control of a region passes from one dispatcher to another, with exactly one in control at every moment. It realises FR-022, FR-023, NFR-018 for REQ-013; see [the use case](README.md).

Before writing the steps: nothing here can be dropped or combined with another use case; the hexagon has no code yet,
so nothing is reused. Each fake adapter is shared by every plan that calls the same port, so a port's step is skipped
in a later plan once an earlier plan has made it.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-013. They are still draft (no one could approve them in this run).
- The use cases it needs are done, from its `needs:` line: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **not yet**. Every real adapter of this plan is in Choices still open on
  [the hexagons page](../../architecture/hexagons.md); steps S-07, S-08, S-09, S-10, S-11 are blocked until their `/vbench:adr` is accepted.
- The `network` service does not exist yet. It is scaffolded with its stack's skill (`/vbench:service`) before
  S-01, once the stack is chosen: no stack is named in `vbench.yaml` (assumed: chosen with `/vbench:adr` first). What the
  scaffold brings, and what this slice leaves out, is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: Region's offer, accept and decline, with exactly one controller (RULE-004) | network · core | unit | AC-007-03, AC-007-04, AC-007-05 | planned |
| S-02 | The driven port `network.RegionStore`, its fake adapter and its contract suite | network · `network.RegionStore` | contract | AC-007-06 | planned |
| S-03 | The driven port `network.Events`, its fake adapter and its contract suite | network · `network.Events` | contract | AC-007-02 | planned |
| S-04 | The driven port `operations.Log`, its fake adapter and its contract suite | operations · `operations.Log` | contract | AC-007-05, AC-007-06 | planned |
| S-05 | The use case `HandOverControlService` behind `network.HandOverControl`, on the fakes | network · core, `network.HandOverControl` | unit | AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07 | planned |
| S-06 | Each criterion through the driving port, on the fakes | network · composition (fakes) | acceptance | AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07 | planned |
| S-07 | The real adapter `store` (outbound) for `network.RegionStore` | network · `adapters/outbound/store` | integration | AC-007-06 | blocked |
| S-08 | The real adapter `messaging` (outbound) for `network.Events` | network · `adapters/outbound/messaging` | integration | AC-007-02 | blocked |
| S-09 | The real adapter `log-client` (outbound) for `operations.Log` | operations · `adapters/outbound/log-client` | integration | AC-007-05, AC-007-06 | blocked |
| S-10 | The real adapter `console/dispatcher` (inbound) for `network.HandOverControl` | network · `adapters/inbound/console/dispatcher` | integration | AC-007-01, AC-007-02, AC-007-03, AC-007-04 | blocked |
| S-11 | The wiring in the composition root, and each criterion end to end on the real adapters | network · composition | system | AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07 | blocked |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, an adapter folder for a real adapter, `composition` for the wiring.

## The picture

The arrows say what must come first; the grey steps wait for a technology decision.

```mermaid
flowchart TD
  S01["S-01 domain"] --> S02["S-02 The driven port network.RegionStore, i"]
  S01["S-01 domain"] --> S03["S-03 The driven port network.Events, its fa"]
  S01["S-01 domain"] --> S04["S-04 The driven port operations.Log, its fa"]
  S02 --> S05["S-05 use case on fakes"]
  S03 --> S05["S-05 use case on fakes"]
  S04 --> S05["S-05 use case on fakes"]
  S05 --> S06["S-06 acceptance on fakes"]
  S06 --> S07["S-07 store"]
  S07 --> S11
  S06 --> S08["S-08 messaging"]
  S08 --> S11
  S06 --> S09["S-09 log-client"]
  S09 --> S11
  S06 --> S10["S-10 console/dispatcher"]
  S10 --> S11
  S11["S-11 wiring, end to end"]
  classDef blocked fill:#eee,stroke:#999,color:#666
  class S07,S08,S09,S10,S11 blocked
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

### S-01 The domain: Region's offer, accept and decline, with exactly one controller (RULE-004)

**Why:** The rules are the part most likely to be wrong and the cheapest to test: they call nothing, so they come first.

**Where it sits:** network · core. It calls no port.

**What we do:**

1. Write a failing unit test in `tests/unit/` for each criterion this step proves, against `Region` alone, with no port.
2. Make it pass with the smallest code in the hexagon's core, naming the RULE- it guards in a comment that says why.
3. Refactor: each refused move returns `Refused(code, message)` with the code and words from the concept's lifecycle table.

**Test level:** unit, because the core calls nothing and its rules are tested alone.

**Check it:** AC-007-03, AC-007-04, AC-007-05.

**You should see:** each test green, and a refused move answering with the exact words the criterion quotes.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-007): the domain: region's offer, accept and decline, with exactly

What was missing: the domain: region's offer, accept and decline, with exactly one controller (rul. Now it is tested.

Refs: UC-007, AC-007-03, AC-007-04, AC-007-05
```

**Next:** S-02, The driven port `network.RegionStore`, its fake adapter and its contra.

### S-02 The driven port `network.RegionStore`, its fake adapter and its contract suite

**Why:** The use case calls `network.RegionStore`, so the port and a trustworthy fake must exist before it.

**Where it sits:** network · port `network.RegionStore` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `network.RegionStore` in `network/ports/` with `find(regionId)`, `save(region)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-007-06.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-007): the driven port `network.regionstore`, its fake adapter and 

What was missing: the driven port `network.regionstore`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-007, AC-007-06
```

**Next:** S-03, The driven port `network.Events`, its fake adapter and its contract su.

### S-03 The driven port `network.Events`, its fake adapter and its contract suite

**Why:** The use case calls `network.Events`, so the port and a trustworthy fake must exist before it.

**Where it sits:** network · port `network.Events` (event). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `network.Events` in `network/ports/` with `publish(event)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-007-02.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-007): the driven port `network.events`, its fake adapter and its c

What was missing: the driven port `network.events`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-007, AC-007-02
```

**Next:** S-04, The driven port `operations.Log`, its fake adapter and its contract su.

### S-04 The driven port `operations.Log`, its fake adapter and its contract suite

**Why:** The use case calls `operations.Log`, so the port and a trustworthy fake must exist before it.

**Where it sits:** operations · port `operations.Log` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `operations.Log` in `operations/ports/` with `write(entry)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-007-05, AC-007-06.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-007): the driven port `operations.log`, its fake adapter and its c

What was missing: the driven port `operations.log`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-007, AC-007-05, AC-007-06
```

**Next:** S-05, The use case `HandOverControlService` behind `network.HandOverControl`.

### S-05 The use case `HandOverControlService` behind `network.HandOverControl`, on the fakes

**Why:** It calls the ports made before, so it comes after them; on fakes, each criterion runs in milliseconds.

**Where it sits:** network · core, behind `network.HandOverControl`.

**What we do:**

1. Write a failing unit test per criterion in `tests/unit/`, calling `HandOverControlService` with the fakes from the steps before.
2. Make it pass: the service only orchestrates; each decision stays in the domain.
3. Name the use case in the service's docstring: `Realises UC-007`.

**Test level:** unit, because the use case is core code tested on fakes.

**Check it:** AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07.

**You should see:** each criterion's test green on the fakes, with the refusals and the events the criteria name.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-007): the use case `handovercontrolservice` behind `network.handov

What was missing: the use case `handovercontrolservice` behind `network.handovercontrol`, on the f. Now it is tested.

Refs: UC-007, AC-007-01, AC-007-02, AC-007-03, AC-007-04
```

**Next:** S-06, Each criterion through the driving port, on the fakes.

### S-06 Each criterion through the driving port, on the fakes

**Why:** It proves each criterion as the person would see it, before any technology is chosen.

**Where it sits:** network · composition with the fake adapters.

**What we do:**

1. Write one test per criterion in `tests/acceptance/`, in the words of [UC-007.feature](UC-007.feature), that drives the driving port.
2. Wire the fakes in a test composition root; no real adapter yet.
3. Run the whole suite.

**Test level:** acceptance, because each test is a criterion.

**Check it:** AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07.

**You should see:** every scenario of the feature file green, but for the timing and accuracy ones left to the system step.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-007): each criterion through the driving port, on the fakes

What was missing: each criterion through the driving port, on the fakes. Now it is tested.

Refs: UC-007, AC-007-01, AC-007-02, AC-007-03, AC-007-04
```

**Next:** S-07, The real adapter `store` (outbound) for `network.RegionStore`.

### S-07 The real adapter `store` (outbound) for `network.RegionStore`

**Blocked.** The technology of `store` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** network · adapter `adapters/outbound/store`. It implements `network.RegionStore` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-007-06.

**Next:** S-08, The real adapter `messaging` (outbound) for `network.Events`.

### S-08 The real adapter `messaging` (outbound) for `network.Events`

**Blocked.** The technology of `messaging` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** network · adapter `adapters/outbound/messaging`. It implements `network.Events` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-007-02.

**Next:** S-09, The real adapter `log-client` (outbound) for `operations.Log`.

### S-09 The real adapter `log-client` (outbound) for `operations.Log`

**Blocked.** The technology of `log-client` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** operations · adapter `adapters/outbound/log-client`. It implements `operations.Log` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-007-05, AC-007-06.

**Next:** S-10, The real adapter `console/dispatcher` (inbound) for `network.HandOverC.

### S-10 The real adapter `console/dispatcher` (inbound) for `network.HandOverControl`

**Blocked.** The technology of `console/dispatcher` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for console/*. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** network · adapter `adapters/inbound/console/dispatcher`. It implements `network.HandOverControl` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-007-01, AC-007-02, AC-007-03, AC-007-04.

**Next:** S-11, The wiring in the composition root, and each criterion end to end on t.

### S-11 The wiring in the composition root, and each criterion end to end on the real adapters

**Blocked** until every real adapter step of this plan is done.

**Where it sits:** network · composition root, which picks the real adapters for each port.

**Test level:** system, because the criteria must hold with the real adapters and the standby node in place.

**Check it, once unblocked:** AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07, each by a test in `tests/e2e` named with its ID.

**Next:** the log, then `/vbench:verify`.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done
only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-007 and its criteria approved by a person: **open**, they are draft |
| D2 Structure | the `network` hexagon; its ports are on [the hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its four diagrams in [diagrams/](diagrams/) |
| D4 Code | S-05: behind `network.HandOverControl`, the service naming `Realises UC-007` |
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
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-007 on this plan? | yes | not asked: no one to answer; left as proposed |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-07 blocked`, 2026-12-25. Why: the technology of `store` is in Choices still open, waiting for OPEN-004.
- `S-08 blocked`, 2026-12-25. Why: the technology of `messaging` is in Choices still open, waiting for OPEN-004.
- `S-09 blocked`, 2026-12-25. Why: the technology of `log-client` is in Choices still open, waiting for OPEN-004.
- `S-10 blocked`, 2026-12-25. Why: the technology of `console/dispatcher` is in Choices still open, waiting for console/*.
- `S-11 blocked`, 2026-12-25. Why: it needs the real adapters of the blocked steps before it.
