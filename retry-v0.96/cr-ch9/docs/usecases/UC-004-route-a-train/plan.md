# Plan: UC-004 Route a train

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-004-route-a-train` (lower case), made once the plan is approved.
**Proves:** AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-07, AC-004-08, AC-004-09, AC-004-10, AC-004-11, AC-004-12, AC-004-13 (from [UC-004.feature](UC-004.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the
bottom are kept as you go, with the same step IDs.

## What we are building, and why

A train has a checked route, acknowledged in its cab, and the interlocking sets the sections ahead of it as it runs. It realises FR-006, FR-007, FR-008, FR-011, NFR-001, NFR-017 for REQ-002; see [the use case](README.md).

Before writing the steps: nothing here can be dropped or combined with another use case; the hexagon has no code yet,
so nothing is reused. Each fake adapter is shared by every plan that calls the same port, so a port's step is skipped
in a later plan once an earlier plan has made it.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-002. They are still draft (no one could approve them in this run).
- The use cases it needs are done, from its `needs:` line: UC-001.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **not yet**. Every real adapter of this plan is in Choices still open on
  [the hexagons page](../../architecture/hexagons.md); steps S-10, S-11, S-12, S-13, S-14, S-15, S-16, S-17 are blocked until their `/vbench:adr` is accepted.
- The `planning` service does not exist yet. It is scaffolded with its stack's skill (`/vbench:service`) before
  S-01, once the stack is chosen: no stack is named in `vbench.yaml` (assumed: chosen with `/vbench:adr` first). What the
  scaffold brings, and what this slice leaves out, is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: TrainRoute and RouteChecker: feasibility (RULE-002, RULE-012), states, activation only on acknowledgement (RULE-003) | planning · core | unit | AC-004-04, AC-004-08, AC-004-09, AC-004-10, AC-004-11, AC-004-12, AC-004-13 | planned |
| S-02 | The driven port `network.Control`, its fake adapter and its contract suite | network · `network.Control` | contract | AC-004-01, AC-004-07, AC-004-09, AC-004-11 | planned |
| S-03 | The driven port `network.Sections`, its fake adapter and its contract suite | network · `network.Sections` | contract | AC-004-01, AC-004-03, AC-004-04, AC-004-06 | planned |
| S-04 | The driven port `planning.RouteStore`, its fake adapter and its contract suite | planning · `planning.RouteStore` | contract | AC-004-01 | planned |
| S-05 | The driven port `planning.Onboard`, its fake adapter and its contract suite | planning · `planning.Onboard` | contract | AC-004-03, AC-004-06, AC-004-10, AC-004-12 | planned |
| S-06 | The driven port `planning.Interlocking`, its fake adapter and its contract suite | planning · `planning.Interlocking` | contract | AC-004-06, AC-004-07, AC-004-08, AC-004-09 | planned |
| S-07 | The driven port `planning.Events`, its fake adapter and its contract suite | planning · `planning.Events` | contract | AC-004-03 | planned |
| S-08 | The use case `RouteTrainService` behind `planning.RouteTrain`, on the fakes | planning · core, `planning.RouteTrain` | unit | AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-06, AC-004-07, AC-004-08, AC-004-09, AC-004-10, AC-004-11, AC-004-12, AC-004-13 | planned |
| S-09 | Each criterion through the driving port, on the fakes | planning · composition (fakes) | acceptance | AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-06, AC-004-07, AC-004-08, AC-004-09, AC-004-10, AC-004-11, AC-004-12, AC-004-13 | planned |
| S-10 | The real adapter `network-client` (outbound) for `network.Control`, `network.Sections` | network · `adapters/outbound/network-client` | integration | AC-004-01, AC-004-07, AC-004-09, AC-004-11, AC-004-03, AC-004-04, AC-004-06 | blocked |
| S-11 | The real adapter `store` (outbound) for `planning.RouteStore` | planning · `adapters/outbound/store` | integration | AC-004-01 | blocked |
| S-12 | The real adapter `onboard-link` (outbound) for `planning.Onboard` | planning · `adapters/outbound/onboard-link` | integration | AC-004-03, AC-004-06, AC-004-10, AC-004-12 | blocked |
| S-13 | The real adapter `interlocking-link` (outbound) for `planning.Interlocking` | planning · `adapters/outbound/interlocking-link` | integration | AC-004-06, AC-004-07, AC-004-08, AC-004-09 | blocked |
| S-14 | The real adapter `messaging` (outbound) for `planning.Events` | planning · `adapters/outbound/messaging` | integration | AC-004-03 | blocked |
| S-15 | The real adapter `console/dispatcher` (inbound) for `planning.RouteTrain` | planning · `adapters/inbound/console/dispatcher` | integration | AC-004-01, AC-004-02, AC-004-03 | blocked |
| S-16 | The real adapter `cab/route-ack` (inbound) for `planning.RouteTrain` | planning · `adapters/inbound/cab/route-ack` | integration | AC-004-01, AC-004-02, AC-004-03 | blocked |
| S-17 | The wiring in the composition root, and each criterion end to end on the real adapters | planning · composition | system | AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-07, AC-004-08, AC-004-09, AC-004-10, AC-004-11, AC-004-12, AC-004-13 | blocked |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, an adapter folder for a real adapter, `composition` for the wiring.

## The picture

The arrows say what must come first; the grey steps wait for a technology decision.

```mermaid
flowchart TD
  S01["S-01 domain"] --> S02["S-02 The driven port network.Control, its f"]
  S01["S-01 domain"] --> S03["S-03 The driven port network.Sections, its "]
  S01["S-01 domain"] --> S04["S-04 The driven port planning.RouteStore, i"]
  S01["S-01 domain"] --> S05["S-05 The driven port planning.Onboard, its "]
  S01["S-01 domain"] --> S06["S-06 The driven port planning.Interlocking,"]
  S01["S-01 domain"] --> S07["S-07 The driven port planning.Events, its f"]
  S02 --> S08["S-08 use case on fakes"]
  S03 --> S08["S-08 use case on fakes"]
  S04 --> S08["S-08 use case on fakes"]
  S05 --> S08["S-08 use case on fakes"]
  S06 --> S08["S-08 use case on fakes"]
  S07 --> S08["S-08 use case on fakes"]
  S08 --> S09["S-09 acceptance on fakes"]
  S09 --> S10["S-10 network-client"]
  S10 --> S17
  S09 --> S11["S-11 store"]
  S11 --> S17
  S09 --> S12["S-12 onboard-link"]
  S12 --> S17
  S09 --> S13["S-13 interlocking-link"]
  S13 --> S17
  S09 --> S14["S-14 messaging"]
  S14 --> S17
  S09 --> S15["S-15 console/dispatcher"]
  S15 --> S17
  S09 --> S16["S-16 cab/route-ack"]
  S16 --> S17
  S17["S-17 wiring, end to end"]
  classDef blocked fill:#eee,stroke:#999,color:#666
  class S10,S11,S12,S13,S14,S15,S16,S17 blocked
```

## Patterns we use

### Anti-Corruption Layer

**Pattern:** Anti-Corruption Layer
**Problem:** an outside system's words and shapes (the existing device, interlocking or neighbour protocols) would leak into the core
**Candidates:** plain code mapping in each caller, which spreads the protocol everywhere; a shared protocol library
**Chosen:** Anti-Corruption Layer: one adapter per outside system translates to the port's words
**Look out for:** an adapter that starts to make decisions; a protocol change must still touch only its adapter (NFR-016)

```mermaid
flowchart LR
  Core --> Port["port in our words"]
  Port --> A["adapter: translates"]
  A --> X["outside protocol"]
```

### Idempotent Consumer

**Pattern:** Idempotent Consumer
**Problem:** a submission or a message can arrive twice (a dispatcher's double click, a repeated device message)
**Candidates:** plain code with no check, which would issue twice; a lock across the whole call
**Chosen:** Idempotent Consumer: each request carries an ID; a repeat returns the first answer
**Look out for:** keeping request IDs long enough; a repeat with a different body must be refused, not merged

```mermaid
flowchart LR
  Req["request with ID"] --> Seen{"seen?"}
  Seen -- yes --> First["first answer"]
  Seen -- no --> Do["do it, keep the ID"]
```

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
**Where it applies:** every planned step, S-01, S-02, S-03, S-04, S-05, S-06, S-07, S-08, S-09
**Source:** Software Sustainability Institute, "Writing readable source code", https://www.software.ac.uk/guide/writing-readable-source-code, as recorded in VBench's practices library (read 2026-12-08); not opened again in this run, which had no web access. Quote: "The golden rule is to be consistent"
**Trade-off:** the tool's rules apply even where we would have chosen otherwise

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does
**Bad practice it prevents:** safety decisions (a margin, a fail-safe default, a refused move) whose reason is lost, so a later change undoes them
**Where it applies:** every planned step, S-01, S-02, S-03, S-04, S-05, S-06, S-07, S-08, S-09
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", as recorded in VBench's practices library (read 2026-12-08); not opened again in this run. Quote: "Why certain design or implementation decisions were adopted"
**Trade-off:** a little more writing for each decision; each such comment names its RULE- or OPEN- ID

## The steps

### S-01 The domain: TrainRoute and RouteChecker: feasibility (RULE-002, RULE-012), states, activation only on acknowledgement (RULE-003)

**Why:** The rules are the part most likely to be wrong and the cheapest to test: they call nothing, so they come first.

**Where it sits:** planning · core. It calls no port.

**What we do:**

1. Write a failing unit test in `tests/unit/` for each criterion this step proves, against `TrainRoute`, `RouteChecker` alone, with no port.
2. Make it pass with the smallest code in the hexagon's core, naming the RULE- it guards in a comment that says why.
3. Refactor: each refused move returns `Refused(code, message)` with the code and words from the concept's lifecycle table.

**Test level:** unit, because the core calls nothing and its rules are tested alone.

**Check it:** AC-004-04, AC-004-08, AC-004-09, AC-004-10, AC-004-11, AC-004-12, AC-004-13.

**You should see:** each test green, and a refused move answering with the exact words the criterion quotes.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): the domain: trainroute and routechecker: feasibility (rule-0

What was missing: the domain: trainroute and routechecker: feasibility (rule-002, rule-012), state. Now it is tested.

Refs: UC-004, AC-004-04, AC-004-08, AC-004-09, AC-004-10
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

**Check it:** AC-004-01, AC-004-07, AC-004-09, AC-004-11.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): the driven port `network.control`, its fake adapter and its 

What was missing: the driven port `network.control`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-004, AC-004-01, AC-004-07, AC-004-09, AC-004-11
```

**Next:** S-03, The driven port `network.Sections`, its fake adapter and its contract .

### S-03 The driven port `network.Sections`, its fake adapter and its contract suite

**Why:** The use case calls `network.Sections`, so the port and a trustworthy fake must exist before it.

**Where it sits:** network · port `network.Sections` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `network.Sections` in `network/ports/` with `state(sectionIds)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-004-01, AC-004-03, AC-004-04, AC-004-06.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): the driven port `network.sections`, its fake adapter and its

What was missing: the driven port `network.sections`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-004, AC-004-01, AC-004-03, AC-004-04, AC-004-06
```

**Next:** S-04, The driven port `planning.RouteStore`, its fake adapter and its contra.

### S-04 The driven port `planning.RouteStore`, its fake adapter and its contract suite

**Why:** The use case calls `planning.RouteStore`, so the port and a trustworthy fake must exist before it.

**Where it sits:** planning · port `planning.RouteStore` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `planning.RouteStore` in `planning/ports/` with `find(routeId)`, `claims(sectionIds, window)`, `save(route)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-004-01.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): the driven port `planning.routestore`, its fake adapter and 

What was missing: the driven port `planning.routestore`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-004, AC-004-01
```

**Next:** S-05, The driven port `planning.Onboard`, its fake adapter and its contract .

### S-05 The driven port `planning.Onboard`, its fake adapter and its contract suite

**Why:** The use case calls `planning.Onboard`, so the port and a trustworthy fake must exist before it. The real one talks to Onboard computer.

**Where it sits:** planning · port `planning.Onboard` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `planning.Onboard` in `planning/ports/` with `sendRoute(trainId, route)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-004-03, AC-004-06, AC-004-10, AC-004-12.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): the driven port `planning.onboard`, its fake adapter and its

What was missing: the driven port `planning.onboard`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-004, AC-004-03, AC-004-06, AC-004-10, AC-004-12
```

**Next:** S-06, The driven port `planning.Interlocking`, its fake adapter and its cont.

### S-06 The driven port `planning.Interlocking`, its fake adapter and its contract suite

**Why:** The use case calls `planning.Interlocking`, so the port and a trustworthy fake must exist before it. The real one talks to Interlocking.

**Where it sits:** planning · port `planning.Interlocking` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `planning.Interlocking` in `planning/ports/` with `requestSet(sectionId)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-004-06, AC-004-07, AC-004-08, AC-004-09.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): the driven port `planning.interlocking`, its fake adapter an

What was missing: the driven port `planning.interlocking`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-004, AC-004-06, AC-004-07, AC-004-08, AC-004-09
```

**Next:** S-07, The driven port `planning.Events`, its fake adapter and its contract s.

### S-07 The driven port `planning.Events`, its fake adapter and its contract suite

**Why:** The use case calls `planning.Events`, so the port and a trustworthy fake must exist before it.

**Where it sits:** planning · port `planning.Events` (event). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `planning.Events` in `planning/ports/` with `publish(event)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-004-03.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): the driven port `planning.events`, its fake adapter and its 

What was missing: the driven port `planning.events`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-004, AC-004-03
```

**Next:** S-08, The use case `RouteTrainService` behind `planning.RouteTrain`, on the .

### S-08 The use case `RouteTrainService` behind `planning.RouteTrain`, on the fakes

**Why:** It calls the ports made before, so it comes after them; on fakes, each criterion runs in milliseconds.

**Where it sits:** planning · core, behind `planning.RouteTrain`.

**What we do:**

1. Write a failing unit test per criterion in `tests/unit/`, calling `RouteTrainService` with the fakes from the steps before.
2. Make it pass: the service only orchestrates; each decision stays in the domain.
3. Name the use case in the service's docstring: `Realises UC-004`.

**Test level:** unit, because the use case is core code tested on fakes.

**Check it:** AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-06, AC-004-07, AC-004-08, AC-004-09, AC-004-10, AC-004-11, AC-004-12, AC-004-13.

**You should see:** each criterion's test green on the fakes, with the refusals and the events the criteria name.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): the use case `routetrainservice` behind `planning.routetrain

What was missing: the use case `routetrainservice` behind `planning.routetrain`, on the fakes. Now it is tested.

Refs: UC-004, AC-004-01, AC-004-02, AC-004-03, AC-004-04
```

**Next:** S-09, Each criterion through the driving port, on the fakes.

### S-09 Each criterion through the driving port, on the fakes

**Why:** It proves each criterion as the person would see it, before any technology is chosen.

**Where it sits:** planning · composition with the fake adapters.

**What we do:**

1. Write one test per criterion in `tests/acceptance/`, in the words of [UC-004.feature](UC-004.feature), that drives the driving port.
2. Wire the fakes in a test composition root; no real adapter yet.
3. Run the whole suite.

**Test level:** acceptance, because each test is a criterion.

**Check it:** AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-06, AC-004-07, AC-004-08, AC-004-09, AC-004-10, AC-004-11, AC-004-12, AC-004-13.

**You should see:** every scenario of the feature file green, but for the timing and accuracy ones left to the system step.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-004): each criterion through the driving port, on the fakes

What was missing: each criterion through the driving port, on the fakes. Now it is tested.

Refs: UC-004, AC-004-01, AC-004-02, AC-004-03, AC-004-04
```

**Next:** S-10, The real adapter `network-client` (outbound) for `network.Control`, `n.

### S-10 The real adapter `network-client` (outbound) for `network.Control`, `network.Sections`

**Blocked.** The technology of `network-client` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** network · adapter `adapters/outbound/network-client`. It implements `network.Control`, `network.Sections` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-004-01, AC-004-07, AC-004-09, AC-004-11, AC-004-03, AC-004-04, AC-004-06.

**Next:** S-11, The real adapter `store` (outbound) for `planning.RouteStore`.

### S-11 The real adapter `store` (outbound) for `planning.RouteStore`

**Blocked.** The technology of `store` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** planning · adapter `adapters/outbound/store`. It implements `planning.RouteStore` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-004-01.

**Next:** S-12, The real adapter `onboard-link` (outbound) for `planning.Onboard`.

### S-12 The real adapter `onboard-link` (outbound) for `planning.Onboard`

**Blocked.** The technology of `onboard-link` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-005. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** planning · adapter `adapters/outbound/onboard-link`. It implements `planning.Onboard` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-004-03, AC-004-06, AC-004-10, AC-004-12.

**Next:** S-13, The real adapter `interlocking-link` (outbound) for `planning.Interloc.

### S-13 The real adapter `interlocking-link` (outbound) for `planning.Interlocking`

**Blocked.** The technology of `interlocking-link` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-003, OPEN-005. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** planning · adapter `adapters/outbound/interlocking-link`. It implements `planning.Interlocking` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-004-06, AC-004-07, AC-004-08, AC-004-09.

**Next:** S-14, The real adapter `messaging` (outbound) for `planning.Events`.

### S-14 The real adapter `messaging` (outbound) for `planning.Events`

**Blocked.** The technology of `messaging` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** planning · adapter `adapters/outbound/messaging`. It implements `planning.Events` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-004-03.

**Next:** S-15, The real adapter `console/dispatcher` (inbound) for `planning.RouteTra.

### S-15 The real adapter `console/dispatcher` (inbound) for `planning.RouteTrain`

**Blocked.** The technology of `console/dispatcher` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for console/*. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** planning · adapter `adapters/inbound/console/dispatcher`. It implements `planning.RouteTrain` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-004-01, AC-004-02, AC-004-03.

**Next:** S-16, The real adapter `cab/route-ack` (inbound) for `planning.RouteTrain`.

### S-16 The real adapter `cab/route-ack` (inbound) for `planning.RouteTrain`

**Blocked.** The technology of `cab/route-ack` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-005. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** planning · adapter `adapters/inbound/cab/route-ack`. It implements `planning.RouteTrain` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-004-01, AC-004-02, AC-004-03.

**Next:** S-17, The wiring in the composition root, and each criterion end to end on t.

### S-17 The wiring in the composition root, and each criterion end to end on the real adapters

**Blocked** until every real adapter step of this plan is done. The timing and accuracy criteria (AC-004-05) are proved only here, on the real parts and the test rig.

**Where it sits:** planning · composition root, which picks the real adapters for each port.

**Test level:** system, because the criteria must hold with the real adapters and the standby node in place.

**Check it, once unblocked:** AC-004-01, AC-004-02, AC-004-03, AC-004-04, AC-004-05, AC-004-06, AC-004-07, AC-004-08, AC-004-09, AC-004-10, AC-004-11, AC-004-12, AC-004-13, each by a test in `tests/e2e` named with its ID.

**Next:** the log, then `/vbench:verify`.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done
only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-004 and its criteria approved by a person: **open**, they are draft |
| D2 Structure | the `planning` hexagon; its ports are on [the hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its four diagrams in [diagrams/](diagrams/) |
| D4 Code | S-08: behind `planning.RouteTrain`, the service naming `Realises UC-004` |
| D5 Unit and integration | S-01, S-02, S-03, S-04, S-05, S-06, S-07, S-08, S-10, S-11, S-12, S-13, S-14, S-15, S-16 |
| D6 System | S-17 (blocked), with S-09 on the fakes before it |
| D7 Static | lint, types and the whole suite green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-17 |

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
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-004 on this plan? | yes | not asked: no one to answer; left as proposed |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-10 blocked`, 2026-12-25. Why: the technology of `network-client` is in Choices still open, waiting for OPEN-004.
- `S-11 blocked`, 2026-12-25. Why: the technology of `store` is in Choices still open, waiting for OPEN-004.
- `S-12 blocked`, 2026-12-25. Why: the technology of `onboard-link` is in Choices still open, waiting for OPEN-005.
- `S-13 blocked`, 2026-12-25. Why: the technology of `interlocking-link` is in Choices still open, waiting for OPEN-003, OPEN-005.
- `S-14 blocked`, 2026-12-25. Why: the technology of `messaging` is in Choices still open, waiting for OPEN-004.
- `S-15 blocked`, 2026-12-25. Why: the technology of `console/dispatcher` is in Choices still open, waiting for console/*.
- `S-16 blocked`, 2026-12-25. Why: the technology of `cab/route-ack` is in Choices still open, waiting for OPEN-005.
- `S-17 blocked`, 2026-12-25. Why: it needs the real adapters of the blocked steps before it.
