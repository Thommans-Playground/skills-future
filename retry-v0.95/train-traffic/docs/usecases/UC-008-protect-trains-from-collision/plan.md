# Plan: UC-008 Protect trains from collision

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-008-protect-trains-from-collision` (lower case), made once the plan is approved.
**Proves:** AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09, AC-008-10, AC-008-11, AC-008-12, AC-008-13 (from [UC-008.feature](UC-008.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the
bottom are kept as you go, with the same step IDs.

## What we are building, and why

No two trains come closer than their safe separation: a predicted conflict is warned early, and a train is stopped automatically when braking must start and no one has removed the conflict. It realises FR-024, FR-025, FR-026, FR-029, FR-030, NFR-004, NFR-005, NFR-009 for REQ-006; see [the use case](README.md).

Before writing the steps: nothing here can be dropped or combined with another use case; the hexagon has no code yet,
so nothing is reused. Each fake adapter is shared by every plan that calls the same port, so a port's step is skipped
in a later plan once an earlier plan has made it.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-006. They are still draft (no one could approve them in this run).
- The use cases it needs are done, from its `needs:` line: UC-001, UC-004.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **not yet**. Every real adapter of this plan is in Choices still open on
  [the hexagons page](../../architecture/hexagons.md); steps S-10, S-11, S-12, S-13, S-14, S-15, S-16 are blocked until their `/vbench:adr` is accepted.
- The `protection` service does not exist yet. It is scaffolded with its stack's skill (`/vbench:service`) before
  S-01, once the stack is chosen: no stack is named in `vbench.yaml` (assumed: chosen with `/vbench:adr` first). What the
  scaffold brings, and what this slice leaves out, is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: ConflictPredictor, SafeSeparation, Conflict and the automatic stop: separation (RULE-007), silent trains (RULE-006), never self-release (RULE-008) | protection · core | unit | AC-008-01, AC-008-03, AC-008-05, AC-008-06, AC-008-07, AC-008-08 | planned |
| S-02 | The driven port `protection.ConflictStore`, its fake adapter and its contract suite | protection · `protection.ConflictStore` | contract | AC-008-01, AC-008-02, AC-008-03, AC-008-10 | planned |
| S-03 | The driven port `protection.OrderStore`, its fake adapter and its contract suite | protection · `protection.OrderStore` | contract | AC-008-01, AC-008-02, AC-008-03, AC-008-10 | planned |
| S-04 | The driven port `protection.Onboard`, its fake adapter and its contract suite | protection · `protection.Onboard` | contract | AC-008-02, AC-008-03, AC-008-04, AC-008-08 | planned |
| S-05 | The driven port `network.Control`, its fake adapter and its contract suite | network · `network.Control` | contract | AC-008-02, AC-008-08, AC-008-12 | planned |
| S-06 | The driven port `protection.Events`, its fake adapter and its contract suite | protection · `protection.Events` | contract | AC-008-01, AC-008-04 | planned |
| S-07 | The driven port `operations.Log`, its fake adapter and its contract suite | operations · `operations.Log` | contract | AC-008-10 | planned |
| S-08 | The use case `ProtectTrainsService` behind `protection.Predict`, on the fakes | protection · core, `protection.Predict` | unit | AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09, AC-008-10 | planned |
| S-09 | Each criterion through the driving port, on the fakes | protection · composition (fakes) | acceptance | AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09, AC-008-10 | planned |
| S-10 | The real adapter `store` (outbound) for `protection.ConflictStore`, `protection.OrderStore` | protection · `adapters/outbound/store` | integration | AC-008-01, AC-008-02, AC-008-03, AC-008-10 | blocked |
| S-11 | The real adapter `onboard-link` (outbound) for `protection.Onboard` | protection · `adapters/outbound/onboard-link` | integration | AC-008-02, AC-008-03, AC-008-04, AC-008-08 | blocked |
| S-12 | The real adapter `network-client` (outbound) for `network.Control` | network · `adapters/outbound/network-client` | integration | AC-008-02, AC-008-08, AC-008-12 | blocked |
| S-13 | The real adapter `messaging` (outbound) for `protection.Events` | protection · `adapters/outbound/messaging` | integration | AC-008-01, AC-008-04 | blocked |
| S-14 | The real adapter `log-client` (outbound) for `operations.Log` | operations · `adapters/outbound/log-client` | integration | AC-008-10 | blocked |
| S-15 | The real adapter `messaging` (inbound) for `protection.Predict` | protection · `adapters/inbound/messaging` | integration | AC-008-01, AC-008-02, AC-008-03, AC-008-04 | blocked |
| S-16 | The wiring in the composition root, and each criterion end to end on the real adapters | protection · composition | system | AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09, AC-008-10, AC-008-11, AC-008-12, AC-008-13 | blocked |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, an adapter folder for a real adapter, `composition` for the wiring.

## The picture

The arrows say what must come first; the grey steps wait for a technology decision.

```mermaid
flowchart TD
  S01["S-01 domain"] --> S02["S-02 The driven port protection.ConflictSto"]
  S01["S-01 domain"] --> S03["S-03 The driven port protection.OrderStore,"]
  S01["S-01 domain"] --> S04["S-04 The driven port protection.Onboard, it"]
  S01["S-01 domain"] --> S05["S-05 The driven port network.Control, its f"]
  S01["S-01 domain"] --> S06["S-06 The driven port protection.Events, its"]
  S01["S-01 domain"] --> S07["S-07 The driven port operations.Log, its fa"]
  S02 --> S08["S-08 use case on fakes"]
  S03 --> S08["S-08 use case on fakes"]
  S04 --> S08["S-08 use case on fakes"]
  S05 --> S08["S-08 use case on fakes"]
  S06 --> S08["S-08 use case on fakes"]
  S07 --> S08["S-08 use case on fakes"]
  S08 --> S09["S-09 acceptance on fakes"]
  S09 --> S10["S-10 store"]
  S10 --> S16
  S09 --> S11["S-11 onboard-link"]
  S11 --> S16
  S09 --> S12["S-12 network-client"]
  S12 --> S16
  S09 --> S13["S-13 messaging"]
  S13 --> S16
  S09 --> S14["S-14 log-client"]
  S14 --> S16
  S09 --> S15["S-15 messaging"]
  S15 --> S16
  S16["S-16 wiring, end to end"]
  classDef blocked fill:#eee,stroke:#999,color:#666
  class S10,S11,S12,S13,S14,S15,S16 blocked
```

## Patterns we use

### Cyclic executive

**Pattern:** Cyclic executive
**Problem:** a prediction cycle must cover every pair each beat within 1 second, in a set order (snapshot, predict, warn, stop)
**Candidates:** threads per train pair, whose order and timing are hard to predict
**Chosen:** Cyclic executive: one loop per region, woken each second, runs a fixed table of jobs on a snapshot
**Look out for:** the pattern's own warning: no job may wait on the network inside the beat, so the snapshot is taken first and messages are sent after

```mermaid
flowchart LR
  Tick["tick each second"] --> Snap["snapshot"]
  Snap --> Pred["predict"]
  Pred --> Act["warn, stop"]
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

### S-01 The domain: ConflictPredictor, SafeSeparation, Conflict and the automatic stop: separation (RULE-007), silent trains (RULE-006), never self-release (RULE-008)

**Why:** The rules are the part most likely to be wrong and the cheapest to test: they call nothing, so they come first.

**Where it sits:** protection · core. It calls no port.

**What we do:**

1. Write a failing unit test in `tests/unit/` for each criterion this step proves, against `ConflictPredictor`, `SafeSeparation`, `Conflict`, `MovementOrder` alone, with no port.
2. Make it pass with the smallest code in the hexagon's core, naming the RULE- it guards in a comment that says why.
3. Refactor: each refused move returns `Refused(code, message)` with the code and words from the concept's lifecycle table.

**Test level:** unit, because the core calls nothing and its rules are tested alone.

**Check it:** AC-008-01, AC-008-03, AC-008-05, AC-008-06, AC-008-07, AC-008-08.

**You should see:** each test green, and a refused move answering with the exact words the criterion quotes.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): the domain: conflictpredictor, safeseparation, conflict and 

What was missing: the domain: conflictpredictor, safeseparation, conflict and the automatic stop: . Now it is tested.

Refs: UC-008, AC-008-01, AC-008-03, AC-008-05, AC-008-06
```

**Next:** S-02, The driven port `protection.ConflictStore`, its fake adapter and its c.

### S-02 The driven port `protection.ConflictStore`, its fake adapter and its contract suite

**Why:** The use case calls `protection.ConflictStore`, so the port and a trustworthy fake must exist before it.

**Where it sits:** protection · port `protection.ConflictStore` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `protection.ConflictStore` in `protection/ports/` with `open(region)`, `save(conflict)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-008-01, AC-008-02, AC-008-03, AC-008-10.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): the driven port `protection.conflictstore`, its fake adapter

What was missing: the driven port `protection.conflictstore`, its fake adapter and its contract su. Now it is tested.

Refs: UC-008, AC-008-01, AC-008-02, AC-008-03, AC-008-10
```

**Next:** S-03, The driven port `protection.OrderStore`, its fake adapter and its cont.

### S-03 The driven port `protection.OrderStore`, its fake adapter and its contract suite

**Why:** The use case calls `protection.OrderStore`, so the port and a trustworthy fake must exist before it.

**Where it sits:** protection · port `protection.OrderStore` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `protection.OrderStore` in `protection/ports/` with `inForce(trainId)`, `save(order)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-008-01, AC-008-02, AC-008-03, AC-008-10.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): the driven port `protection.orderstore`, its fake adapter an

What was missing: the driven port `protection.orderstore`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-008, AC-008-01, AC-008-02, AC-008-03, AC-008-10
```

**Next:** S-04, The driven port `protection.Onboard`, its fake adapter and its contrac.

### S-04 The driven port `protection.Onboard`, its fake adapter and its contract suite

**Why:** The use case calls `protection.Onboard`, so the port and a trustworthy fake must exist before it. The real one talks to Onboard computer.

**Where it sits:** protection · port `protection.Onboard` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `protection.Onboard` in `protection/ports/` with `warn(trainId, conflict)`, `brakeToStop(trainId)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-008-02, AC-008-03, AC-008-04, AC-008-08.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): the driven port `protection.onboard`, its fake adapter and i

What was missing: the driven port `protection.onboard`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-008, AC-008-02, AC-008-03, AC-008-04, AC-008-08
```

**Next:** S-05, The driven port `network.Control`, its fake adapter and its contract s.

### S-05 The driven port `network.Control`, its fake adapter and its contract suite

**Why:** The use case calls `network.Control`, so the port and a trustworthy fake must exist before it.

**Where it sits:** network · port `network.Control` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `network.Control` in `network/ports/` with `controller(regionId)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-008-02, AC-008-08, AC-008-12.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): the driven port `network.control`, its fake adapter and its 

What was missing: the driven port `network.control`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-008, AC-008-02, AC-008-08, AC-008-12
```

**Next:** S-06, The driven port `protection.Events`, its fake adapter and its contract.

### S-06 The driven port `protection.Events`, its fake adapter and its contract suite

**Why:** The use case calls `protection.Events`, so the port and a trustworthy fake must exist before it.

**Where it sits:** protection · port `protection.Events` (event). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `protection.Events` in `protection/ports/` with `publish(event)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-008-01, AC-008-04.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): the driven port `protection.events`, its fake adapter and it

What was missing: the driven port `protection.events`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-008, AC-008-01, AC-008-04
```

**Next:** S-07, The driven port `operations.Log`, its fake adapter and its contract su.

### S-07 The driven port `operations.Log`, its fake adapter and its contract suite

**Why:** The use case calls `operations.Log`, so the port and a trustworthy fake must exist before it.

**Where it sits:** operations · port `operations.Log` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `operations.Log` in `operations/ports/` with `write(entry)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-008-10.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): the driven port `operations.log`, its fake adapter and its c

What was missing: the driven port `operations.log`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-008, AC-008-10
```

**Next:** S-08, The use case `ProtectTrainsService` behind `protection.Predict`, on th.

### S-08 The use case `ProtectTrainsService` behind `protection.Predict`, on the fakes

**Why:** It calls the ports made before, so it comes after them; on fakes, each criterion runs in milliseconds.

**Where it sits:** protection · core, behind `protection.Predict`.

**What we do:**

1. Write a failing unit test per criterion in `tests/unit/`, calling `ProtectTrainsService` with the fakes from the steps before.
2. Make it pass: the service only orchestrates; each decision stays in the domain.
3. Name the use case in the service's docstring: `Realises UC-008`.

**Test level:** unit, because the use case is core code tested on fakes.

**Check it:** AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09, AC-008-10.

**You should see:** each criterion's test green on the fakes, with the refusals and the events the criteria name.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): the use case `protecttrainsservice` behind `protection.predi

What was missing: the use case `protecttrainsservice` behind `protection.predict`, on the fakes. Now it is tested.

Refs: UC-008, AC-008-01, AC-008-02, AC-008-03, AC-008-04
```

**Next:** S-09, Each criterion through the driving port, on the fakes.

### S-09 Each criterion through the driving port, on the fakes

**Why:** It proves each criterion as the person would see it, before any technology is chosen.

**Where it sits:** protection · composition with the fake adapters.

**What we do:**

1. Write one test per criterion in `tests/acceptance/`, in the words of [UC-008.feature](UC-008.feature), that drives the driving port.
2. Wire the fakes in a test composition root; no real adapter yet.
3. Run the whole suite.

**Test level:** acceptance, because each test is a criterion.

**Check it:** AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09, AC-008-10.

**You should see:** every scenario of the feature file green, but for the timing and accuracy ones left to the system step.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-008): each criterion through the driving port, on the fakes

What was missing: each criterion through the driving port, on the fakes. Now it is tested.

Refs: UC-008, AC-008-01, AC-008-02, AC-008-03, AC-008-04
```

**Next:** S-10, The real adapter `store` (outbound) for `protection.ConflictStore`, `p.

### S-10 The real adapter `store` (outbound) for `protection.ConflictStore`, `protection.OrderStore`

**Blocked.** The technology of `store` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** protection · adapter `adapters/outbound/store`. It implements `protection.ConflictStore`, `protection.OrderStore` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-008-01, AC-008-02, AC-008-03, AC-008-10.

**Next:** S-11, The real adapter `onboard-link` (outbound) for `protection.Onboard`.

### S-11 The real adapter `onboard-link` (outbound) for `protection.Onboard`

**Blocked.** The technology of `onboard-link` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-005. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** protection · adapter `adapters/outbound/onboard-link`. It implements `protection.Onboard` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-008-02, AC-008-03, AC-008-04, AC-008-08.

**Next:** S-12, The real adapter `network-client` (outbound) for `network.Control`.

### S-12 The real adapter `network-client` (outbound) for `network.Control`

**Blocked.** The technology of `network-client` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** network · adapter `adapters/outbound/network-client`. It implements `network.Control` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-008-02, AC-008-08, AC-008-12.

**Next:** S-13, The real adapter `messaging` (outbound) for `protection.Events`.

### S-13 The real adapter `messaging` (outbound) for `protection.Events`

**Blocked.** The technology of `messaging` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** protection · adapter `adapters/outbound/messaging`. It implements `protection.Events` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-008-01, AC-008-04.

**Next:** S-14, The real adapter `log-client` (outbound) for `operations.Log`.

### S-14 The real adapter `log-client` (outbound) for `operations.Log`

**Blocked.** The technology of `log-client` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** operations · adapter `adapters/outbound/log-client`. It implements `operations.Log` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-008-10.

**Next:** S-15, The real adapter `messaging` (inbound) for `protection.Predict`.

### S-15 The real adapter `messaging` (inbound) for `protection.Predict`

**Blocked.** The technology of `messaging` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** protection · adapter `adapters/inbound/messaging`. It implements `protection.Predict` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-008-01, AC-008-02, AC-008-03, AC-008-04.

**Next:** S-16, The wiring in the composition root, and each criterion end to end on t.

### S-16 The wiring in the composition root, and each criterion end to end on the real adapters

**Blocked** until every real adapter step of this plan is done. The timing and accuracy criteria (AC-008-11, AC-008-12, AC-008-13) are proved only here, on the real parts and the test rig.

**Where it sits:** protection · composition root, which picks the real adapters for each port.

**Test level:** system, because the criteria must hold with the real adapters and the standby node in place.

**Check it, once unblocked:** AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05, AC-008-06, AC-008-07, AC-008-08, AC-008-09, AC-008-10, AC-008-11, AC-008-12, AC-008-13, each by a test in `tests/e2e` named with its ID.

**Next:** the log, then `/vbench:verify`.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done
only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-008 and its criteria approved by a person: **open**, they are draft |
| D2 Structure | the `protection` hexagon; its ports are on [the hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its four diagrams in [diagrams/](diagrams/) |
| D4 Code | S-08: behind `protection.Predict`, the service naming `Realises UC-008` |
| D5 Unit and integration | S-01, S-02, S-03, S-04, S-05, S-06, S-07, S-08, S-10, S-11, S-12, S-13, S-14, S-15 |
| D6 System | S-16 (blocked), with S-09 on the fakes before it |
| D7 Static | lint, types and the whole suite green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-16 |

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
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-008 on this plan? | yes | not asked: no one to answer; left as proposed |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-10 blocked`, 2026-12-25. Why: the technology of `store` is in Choices still open, waiting for OPEN-004.
- `S-11 blocked`, 2026-12-25. Why: the technology of `onboard-link` is in Choices still open, waiting for OPEN-005.
- `S-12 blocked`, 2026-12-25. Why: the technology of `network-client` is in Choices still open, waiting for OPEN-004.
- `S-13 blocked`, 2026-12-25. Why: the technology of `messaging` is in Choices still open, waiting for OPEN-004.
- `S-14 blocked`, 2026-12-25. Why: the technology of `log-client` is in Choices still open, waiting for OPEN-004.
- `S-15 blocked`, 2026-12-25. Why: the technology of `messaging` is in Choices still open, waiting for OPEN-004.
- `S-16 blocked`, 2026-12-25. Why: it needs the real adapters of the blocked steps before it.
