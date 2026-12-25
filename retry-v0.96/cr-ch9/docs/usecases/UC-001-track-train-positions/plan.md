# Plan: UC-001 Track train positions

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-001-track-train-positions` (lower case), made once the plan is approved.
**Proves:** AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-13, AC-001-12 (from [UC-001.feature](UC-001.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the
bottom are kept as you go, with the same step IDs.

## What we are building, and why

Every running train has one current position and speed, with its accuracy, that every other part of the system can trust. It realises FR-012, FR-013, FR-029, NFR-002, NFR-011, NFR-012, NFR-013, NFR-015, NFR-017 for REQ-003; see [the use case](README.md).

**Riskiest first.** This is the project's first plan. The product plan's riskiest assumption is position accuracy
(OPEN-010): fusing GPS, odometry and detector passages into one position within 10 yards, including in tunnels. So this
plan is a thin slice through every layer with one input of each kind: one train, one GPS fix, one odometry reading,
one detector passage, one event out and one screen line in a test console. It proves the core's main abstraction
(the fused position) and the event that every other use case follows. It leaves for later plans: every other device
type and many trains at once (load, NFR-002), the real devices (blocked below), and the regional display (UC-002).

Before writing the steps: nothing here can be dropped or combined with another use case; the hexagon has no code yet,
so nothing is reused. Each fake adapter is shared by every plan that calls the same port, so a port's step is skipped
in a later plan once an earlier plan has made it.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-003. They are still draft (no one could approve them in this run).
- The use cases it needs are done, from its `needs:` line: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **not yet**. Every real adapter of this plan is in Choices still open on
  [the hexagons page](../../architecture/hexagons.md); steps S-08, S-09, S-10, S-11, S-12, S-13, S-14, S-16 are blocked until their `/vbench:adr` is accepted.
- The `tracking` service does not exist yet. It is scaffolded with its stack's skill (`/vbench:service`) before
  S-01, once the stack is chosen: no stack is named in `vbench.yaml` (assumed: chosen with `/vbench:adr` first). What the
  scaffold brings, and what this slice leaves out, is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: Train with its fusion and placement rules: fused position, accuracy, degraded mark, silent after the staleness limit (RULE-005, RULE-006) | tracking · core | unit | AC-001-02, AC-001-03, AC-001-06, AC-001-07, AC-001-11 | planned |
| S-02 | The driven port `tracking.TrainStore`, its fake adapter and its contract suite | tracking · `tracking.TrainStore` | contract | AC-001-06, AC-001-11, AC-001-12 | planned |
| S-03 | The driven port `network.Sections`, its fake adapter and its contract suite | network · `network.Sections` | contract | AC-001-01, AC-001-11 | planned |
| S-04 | The driven port `tracking.Events`, its fake adapter and its contract suite | tracking · `tracking.Events` | contract | AC-001-01, AC-001-02, AC-001-04, AC-001-06 | planned |
| S-05 | The driven port `Clock`, its fake adapter and its contract suite | tracking · `Clock` | contract | AC-001-06, AC-001-08, AC-001-13 | planned |
| S-06 | The use case `ReportFixService` behind `tracking.ReportFix`, `tracking.Watchdog`, on the fakes | tracking · core, `tracking.ReportFix`, `tracking.Watchdog` | unit | AC-001-01, AC-001-02, AC-001-03, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11 | planned |
| S-07 | Each criterion through the driving port, on the fakes | tracking · composition (fakes) | acceptance | AC-001-01, AC-001-02, AC-001-03, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11 | planned |
| S-08 | The real adapter `store` (outbound) for `tracking.TrainStore` | tracking · `adapters/outbound/store` | integration | AC-001-06, AC-001-11, AC-001-12 | blocked |
| S-09 | The real adapter `network-client` (outbound) for `network.Sections` | network · `adapters/outbound/network-client` | integration | AC-001-01, AC-001-11 | blocked |
| S-10 | The real adapter `messaging` (outbound) for `tracking.Events` | tracking · `adapters/outbound/messaging` | integration | AC-001-01, AC-001-02, AC-001-04, AC-001-06 | blocked |
| S-11 | The real adapter `gps-time` (outbound) for `Clock` | tracking · `adapters/outbound/gps-time` | integration | AC-001-06, AC-001-08, AC-001-13 | blocked |
| S-12 | The real adapter `gps-receiver` (inbound) for `tracking.ReportFix` | tracking · `adapters/inbound/gps-receiver` | integration | AC-001-01, AC-001-02, AC-001-03, AC-001-04 | blocked |
| S-13 | The real adapter `detector-link` (inbound) for `tracking.ReportFix` | tracking · `adapters/inbound/detector-link` | integration | AC-001-01, AC-001-02, AC-001-03, AC-001-04 | blocked |
| S-14 | The real adapter `onboard-link` (inbound) for `tracking.ReportFix` | tracking · `adapters/inbound/onboard-link` | integration | AC-001-01, AC-001-02, AC-001-03, AC-001-04 | blocked |
| S-15 | The real adapter `timer` (inbound) for `tracking.Watchdog` | tracking · `adapters/inbound/timer` | integration | AC-001-06 | planned |
| S-16 | The wiring in the composition root, and each criterion end to end on the real adapters | tracking · composition | system | AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-13, AC-001-12 | blocked |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, an adapter folder for a real adapter, `composition` for the wiring.

## The picture

The arrows say what must come first; the grey steps wait for a technology decision.

```mermaid
flowchart TD
  S01["S-01 domain"] --> S02["S-02 The driven port tracking.TrainStore, i"]
  S01["S-01 domain"] --> S03["S-03 The driven port network.Sections, its "]
  S01["S-01 domain"] --> S04["S-04 The driven port tracking.Events, its f"]
  S01["S-01 domain"] --> S05["S-05 The driven port Clock, its fake adapte"]
  S02 --> S06["S-06 use case on fakes"]
  S03 --> S06["S-06 use case on fakes"]
  S04 --> S06["S-06 use case on fakes"]
  S05 --> S06["S-06 use case on fakes"]
  S06 --> S07["S-07 acceptance on fakes"]
  S07 --> S08["S-08 store"]
  S08 --> S16
  S07 --> S09["S-09 network-client"]
  S09 --> S16
  S07 --> S10["S-10 messaging"]
  S10 --> S16
  S07 --> S11["S-11 gps-time"]
  S11 --> S16
  S07 --> S12["S-12 gps-receiver"]
  S12 --> S16
  S07 --> S13["S-13 detector-link"]
  S13 --> S16
  S07 --> S14["S-14 onboard-link"]
  S14 --> S16
  S07 --> S15["S-15 timer"]
  S15 --> S16
  S16["S-16 wiring, end to end"]
  classDef blocked fill:#eee,stroke:#999,color:#666
  class S08,S09,S10,S11,S12,S13,S14,S16 blocked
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
**Where it applies:** every planned step, S-01, S-02, S-03, S-04, S-05, S-06, S-07, S-15
**Source:** Software Sustainability Institute, "Writing readable source code", https://www.software.ac.uk/guide/writing-readable-source-code, as recorded in VBench's practices library (read 2026-12-08); not opened again in this run, which had no web access. Quote: "The golden rule is to be consistent"
**Trade-off:** the tool's rules apply even where we would have chosen otherwise

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does
**Bad practice it prevents:** safety decisions (a margin, a fail-safe default, a refused move) whose reason is lost, so a later change undoes them
**Where it applies:** every planned step, S-01, S-02, S-03, S-04, S-05, S-06, S-07, S-15
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", as recorded in VBench's practices library (read 2026-12-08); not opened again in this run. Quote: "Why certain design or implementation decisions were adopted"
**Trade-off:** a little more writing for each decision; each such comment names its RULE- or OPEN- ID

## The steps

### S-01 The domain: Train with its fusion and placement rules: fused position, accuracy, degraded mark, silent after the staleness limit (RULE-005, RULE-006)

**Why:** The rules are the part most likely to be wrong and the cheapest to test: they call nothing, so they come first.

**Where it sits:** tracking · core. It calls no port.

**What we do:**

1. Write a failing unit test in `tests/unit/` for each criterion this step proves, against `Train`, `PositionFix`, `TrainPosition` alone, with no port.
2. Make it pass with the smallest code in the hexagon's core, naming the RULE- it guards in a comment that says why.
3. Refactor: each refused move returns `Refused(code, message)` with the code and words from the concept's lifecycle table.

**Test level:** unit, because the core calls nothing and its rules are tested alone.

**Check it:** AC-001-02, AC-001-03, AC-001-06, AC-001-07, AC-001-11.

**You should see:** each test green, and a refused move answering with the exact words the criterion quotes.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): the domain: train with its fusion and placement rules: fused

What was missing: the domain: train with its fusion and placement rules: fused position, accuracy,. Now it is tested.

Refs: UC-001, AC-001-02, AC-001-03, AC-001-06, AC-001-07
```

**Next:** S-02, The driven port `tracking.TrainStore`, its fake adapter and its contra.

### S-02 The driven port `tracking.TrainStore`, its fake adapter and its contract suite

**Why:** The use case calls `tracking.TrainStore`, so the port and a trustworthy fake must exist before it.

**Where it sits:** tracking · port `tracking.TrainStore` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `tracking.TrainStore` in `tracking/ports/` with `find(trainId)`, `all()`, `save(train)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-001-06, AC-001-11, AC-001-12.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): the driven port `tracking.trainstore`, its fake adapter and 

What was missing: the driven port `tracking.trainstore`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-001, AC-001-06, AC-001-11, AC-001-12
```

**Next:** S-03, The driven port `network.Sections`, its fake adapter and its contract .

### S-03 The driven port `network.Sections`, its fake adapter and its contract suite

**Why:** The use case calls `network.Sections`, so the port and a trustworthy fake must exist before it.

**Where it sits:** network · port `network.Sections` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `network.Sections` in `network/ports/` with `locate(location)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-001-01, AC-001-11.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): the driven port `network.sections`, its fake adapter and its

What was missing: the driven port `network.sections`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-001, AC-001-01, AC-001-11
```

**Next:** S-04, The driven port `tracking.Events`, its fake adapter and its contract s.

### S-04 The driven port `tracking.Events`, its fake adapter and its contract suite

**Why:** The use case calls `tracking.Events`, so the port and a trustworthy fake must exist before it.

**Where it sits:** tracking · port `tracking.Events` (event). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `tracking.Events` in `tracking/ports/` with `publish(event)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-001-01, AC-001-02, AC-001-04, AC-001-06.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): the driven port `tracking.events`, its fake adapter and its 

What was missing: the driven port `tracking.events`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-001, AC-001-01, AC-001-02, AC-001-04, AC-001-06
```

**Next:** S-05, The driven port `Clock`, its fake adapter and its contract suite.

### S-05 The driven port `Clock`, its fake adapter and its contract suite

**Why:** The use case calls `Clock`, so the port and a trustworthy fake must exist before it. The real one talks to Navstar GPS.

**Where it sits:** tracking · port `Clock` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `Clock` in `tracking/ports/` with `now()`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-001-06, AC-001-08, AC-001-13.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): the driven port `clock`, its fake adapter and its contract s

What was missing: the driven port `clock`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-001, AC-001-06, AC-001-08, AC-001-13
```

**Next:** S-06, The use case `ReportFixService` behind `tracking.ReportFix`, `tracking.

### S-06 The use case `ReportFixService` behind `tracking.ReportFix`, `tracking.Watchdog`, on the fakes

**Why:** It calls the ports made before, so it comes after them; on fakes, each criterion runs in milliseconds.

**Where it sits:** tracking · core, behind `tracking.ReportFix`, `tracking.Watchdog`.

**What we do:**

1. Write a failing unit test per criterion in `tests/unit/`, calling `ReportFixService` with the fakes from the steps before.
2. Make it pass: the service only orchestrates; each decision stays in the domain.
3. Name the use case in the service's docstring: `Realises UC-001`.

**Test level:** unit, because the use case is core code tested on fakes.

**Check it:** AC-001-01, AC-001-02, AC-001-03, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11.

**You should see:** each criterion's test green on the fakes, with the refusals and the events the criteria name.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): the use case `reportfixservice` behind `tracking.reportfix`,

What was missing: the use case `reportfixservice` behind `tracking.reportfix`, `tracking.watchdog`. Now it is tested.

Refs: UC-001, AC-001-01, AC-001-02, AC-001-03, AC-001-06
```

**Next:** S-07, Each criterion through the driving port, on the fakes.

### S-07 Each criterion through the driving port, on the fakes

**Why:** It proves each criterion as the person would see it, before any technology is chosen.

**Where it sits:** tracking · composition with the fake adapters.

**What we do:**

1. Write one test per criterion in `tests/acceptance/`, in the words of [UC-001.feature](UC-001.feature), that drives the driving port.
2. Wire the fakes in a test composition root; no real adapter yet.
3. Run the whole suite.

**Test level:** acceptance, because each test is a criterion.

**Check it:** AC-001-01, AC-001-02, AC-001-03, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11.

**You should see:** every scenario of the feature file green, but for the timing and accuracy ones left to the system step.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): each criterion through the driving port, on the fakes

What was missing: each criterion through the driving port, on the fakes. Now it is tested.

Refs: UC-001, AC-001-01, AC-001-02, AC-001-03, AC-001-06
```

**Next:** S-08, The real adapter `store` (outbound) for `tracking.TrainStore`.

### S-08 The real adapter `store` (outbound) for `tracking.TrainStore`

**Blocked.** The technology of `store` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** tracking · adapter `adapters/outbound/store`. It implements `tracking.TrainStore` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-001-06, AC-001-11, AC-001-12.

**Next:** S-09, The real adapter `network-client` (outbound) for `network.Sections`.

### S-09 The real adapter `network-client` (outbound) for `network.Sections`

**Blocked.** The technology of `network-client` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** network · adapter `adapters/outbound/network-client`. It implements `network.Sections` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-001-01, AC-001-11.

**Next:** S-10, The real adapter `messaging` (outbound) for `tracking.Events`.

### S-10 The real adapter `messaging` (outbound) for `tracking.Events`

**Blocked.** The technology of `messaging` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** tracking · adapter `adapters/outbound/messaging`. It implements `tracking.Events` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-001-01, AC-001-02, AC-001-04, AC-001-06.

**Next:** S-11, The real adapter `gps-time` (outbound) for `Clock`.

### S-11 The real adapter `gps-time` (outbound) for `Clock`

**Blocked.** The technology of `gps-time` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-010. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** tracking · adapter `adapters/outbound/gps-time`. It implements `Clock` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-001-06, AC-001-08, AC-001-13.

**Next:** S-12, The real adapter `gps-receiver` (inbound) for `tracking.ReportFix`.

### S-12 The real adapter `gps-receiver` (inbound) for `tracking.ReportFix`

**Blocked.** The technology of `gps-receiver` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-010. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** tracking · adapter `adapters/inbound/gps-receiver`. It implements `tracking.ReportFix` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-001-01, AC-001-02, AC-001-03, AC-001-04.

**Next:** S-13, The real adapter `detector-link` (inbound) for `tracking.ReportFix`.

### S-13 The real adapter `detector-link` (inbound) for `tracking.ReportFix`

**Blocked.** The technology of `detector-link` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-005. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** tracking · adapter `adapters/inbound/detector-link`. It implements `tracking.ReportFix` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-001-01, AC-001-02, AC-001-03, AC-001-04.

**Next:** S-14, The real adapter `onboard-link` (inbound) for `tracking.ReportFix`.

### S-14 The real adapter `onboard-link` (inbound) for `tracking.ReportFix`

**Blocked.** The technology of `onboard-link` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-005. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** tracking · adapter `adapters/inbound/onboard-link`. It implements `tracking.ReportFix` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-001-01, AC-001-02, AC-001-03, AC-001-04.

**Next:** S-15, The real adapter `timer` (inbound) for `tracking.Watchdog`.

### S-15 The real adapter `timer` (inbound) for `tracking.Watchdog`

**Why:** the watchdog needs a beat; the runtime's timer is already chosen on the hexagons page, so this adapter is not blocked.

**Where it sits:** tracking · adapter `adapters/inbound/timer`, implementing `tracking.Watchdog`.

**What we do:**

1. Write an integration test in `tests/integration/` that runs the real timer at a short beat and sees the port called each beat.
2. Make it pass with the smallest adapter over the runtime's timer.

**Test level:** integration, because it uses the real runtime timer.

**Check it:** AC-001-06.

**You should see:** the watchdog port called once a beat, and a train past its staleness limit turned Silent.

**If it does not work:** look at the beat against the staleness limit first. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-001): timer adapter for the watchdog

The watchdog had no beat outside the tests; now the runtime's timer drives it.

Refs: UC-001, AC-001-06
```

**Next:** S-16, The wiring in the composition root, and each criterion end to end on t.

### S-16 The wiring in the composition root, and each criterion end to end on the real adapters

**Blocked** until every real adapter step of this plan is done. The timing and accuracy criteria (AC-001-04, AC-001-05, AC-001-13, AC-001-12) are proved only here, on the real parts and the test rig.

**Where it sits:** tracking · composition root, which picks the real adapters for each port.

**Test level:** system, because the criteria must hold with the real adapters and the standby node in place.

**Check it, once unblocked:** AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-13, AC-001-12, each by a test in `tests/e2e` named with its ID.

**Next:** the log, then `/vbench:verify`.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done
only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-001 and its criteria approved by a person: **open**, they are draft |
| D2 Structure | the `tracking` hexagon; its ports are on [the hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its four diagrams in [diagrams/](diagrams/) |
| D4 Code | S-06: behind `tracking.ReportFix`, `tracking.Watchdog`, the service naming `Realises UC-001` |
| D5 Unit and integration | S-01, S-02, S-03, S-04, S-05, S-06, S-08, S-09, S-10, S-11, S-12, S-13, S-14, S-15 |
| D6 System | S-16 (blocked), with S-07 on the fakes before it |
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
| 2026-12-25 | Riskiest first: make this the first plan, as a thin slice through every layer with one input of each kind? | yes | assumed: yes |
| 2026-12-25 | Record the open adapter technologies with /vbench:adr before building? | yes, before the blocked steps | assumed: later; the blocked steps wait |
| 2026-12-25 | Run the research helper for findings and references? | yes | assumed: no, no web searches approved |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-001 on this plan? | yes | not asked: no one to answer; left as proposed |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-08 blocked`, 2026-12-25. Why: the technology of `store` is in Choices still open, waiting for OPEN-004.
- `S-09 blocked`, 2026-12-25. Why: the technology of `network-client` is in Choices still open, waiting for OPEN-004.
- `S-10 blocked`, 2026-12-25. Why: the technology of `messaging` is in Choices still open, waiting for OPEN-004.
- `S-11 blocked`, 2026-12-25. Why: the technology of `gps-time` is in Choices still open, waiting for OPEN-010.
- `S-12 blocked`, 2026-12-25. Why: the technology of `gps-receiver` is in Choices still open, waiting for OPEN-010.
- `S-13 blocked`, 2026-12-25. Why: the technology of `detector-link` is in Choices still open, waiting for OPEN-005.
- `S-14 blocked`, 2026-12-25. Why: the technology of `onboard-link` is in Choices still open, waiting for OPEN-005.
- `S-16 blocked`, 2026-12-25. Why: it needs the real adapters of the blocked steps before it.
