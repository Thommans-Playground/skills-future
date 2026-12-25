# Plan: UC-014 Keep the system running through a node failure

**Status:** proposed (was approved; CR-001 changed its use case, which is back to draft). (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-014-keep-running-through-node-failure` (lower case), made once the plan is approved.
**Proves:** AC-014-01, AC-014-02, AC-014-03, AC-014-04, AC-014-05, AC-014-06, AC-014-07, AC-014-08, AC-014-10, AC-014-09 (from [UC-014.feature](UC-014.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the
bottom are kept as you go, with the same step IDs.

## What we are building, and why

Every capability keeps answering when a node fails, the system operator sees and repairs it, and data can be restored from backup with nothing accepted lost. It realises FR-039, FR-040, FR-041, FR-042, FR-053, FR-044, NFR-007, NFR-023, NFR-010, NFR-011 for REQ-010, REQ-011; see [the use case](README.md).

Before writing the steps: nothing here can be dropped or combined with another use case; the hexagon has no code yet,
so nothing is reused. Each fake adapter is shared by every plan that calls the same port, so a port's step is skipped
in a later plan once an earlier plan has made it.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-010, REQ-011. They are still draft (no one could approve them in this run).
- The use cases it needs are done, from its `needs:` line: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **not yet**. Every real adapter of this plan is in Choices still open on
  [the hexagons page](../../architecture/hexagons.md); steps S-09, S-10, S-11, S-12, S-13, S-14, S-15 are blocked until their `/vbench:adr` is accepted.
- The `operations` service does not exist yet. It is scaffolded with its stack's skill (`/vbench:service`) before
  S-01, once the stack is chosen: no stack is named in `vbench.yaml` (assumed: chosen with `/vbench:adr` first). What the
  scaffold brings, and what this slice leaves out, is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: Node and FailoverPolicy: take over without loss (RULE-014), refuse taking an active node out | operations · core | unit | AC-014-05, AC-014-07 | planned |
| S-02 | The driven port `operations.NodeStore`, its fake adapter and its contract suite | operations · `operations.NodeStore` | contract | AC-014-01, AC-014-06, AC-014-08, AC-014-10 | planned |
| S-03 | The driven port `operations.BackupStore`, its fake adapter and its contract suite | operations · `operations.BackupStore` | contract | AC-014-01, AC-014-06, AC-014-08, AC-014-10 | planned |
| S-04 | The driven port `operations.LogStore`, its fake adapter and its contract suite | operations · `operations.LogStore` | contract | AC-014-08, AC-014-10 | planned |
| S-05 | The driven port `operations.Alerts`, its fake adapter and its contract suite | operations · `operations.Alerts` | contract | AC-014-02, AC-014-07 | planned |
| S-06 | The driven port `operations.Events`, its fake adapter and its contract suite | operations · `operations.Events` | contract | AC-014-01 | planned |
| S-07 | The use case `KeepRunningService` behind `operations.Heartbeat`, `operations.NodeHealth`, `operations.Restore`, `operations.Log`, on the fakes | operations · core, `operations.Heartbeat`, `operations.NodeHealth`, `operations.Restore`, `operations.Log` | unit | AC-014-01, AC-014-02, AC-014-03, AC-014-04, AC-014-05, AC-014-06, AC-014-07, AC-014-08, AC-014-10 | planned |
| S-08 | Each criterion through the driving port, on the fakes | operations · composition (fakes) | acceptance | AC-014-01, AC-014-02, AC-014-03, AC-014-04, AC-014-05, AC-014-06, AC-014-07, AC-014-08, AC-014-10 | planned |
| S-09 | The real adapter `store` (outbound) for `operations.NodeStore`, `operations.LogStore` | operations · `adapters/outbound/store` | integration | AC-014-01, AC-014-06, AC-014-08, AC-014-10 | blocked |
| S-10 | The real adapter `backup-store` (outbound) for `operations.BackupStore` | operations · `adapters/outbound/backup-store` | integration | AC-014-01, AC-014-06, AC-014-08, AC-014-10 | blocked |
| S-11 | The real adapter `alerts` (outbound) for `operations.Alerts` | operations · `adapters/outbound/alerts` | integration | AC-014-02, AC-014-07 | blocked |
| S-12 | The real adapter `messaging` (outbound) for `operations.Events` | operations · `adapters/outbound/messaging` | integration | AC-014-01 | blocked |
| S-13 | The real adapter `console/operator` (inbound) for `operations.NodeHealth`, `operations.Restore`, `operations.Log` | operations · `adapters/inbound/console/operator` | integration | AC-014-01, AC-014-08, AC-014-10 | blocked |
| S-14 | The real adapter `node-agent` (inbound) for `operations.Heartbeat` | operations · `adapters/inbound/node-agent` | integration | AC-014-01, AC-014-02, AC-014-03, AC-014-07 | blocked |
| S-15 | The wiring in the composition root, and each criterion end to end on the real adapters | operations · composition | system | AC-014-01, AC-014-02, AC-014-03, AC-014-04, AC-014-05, AC-014-06, AC-014-07, AC-014-08, AC-014-10, AC-014-09 | blocked |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, an adapter folder for a real adapter, `composition` for the wiring.

## The picture

The arrows say what must come first; the grey steps wait for a technology decision.

```mermaid
flowchart TD
  S01["S-01 domain"] --> S02["S-02 The driven port operations.NodeStore, "]
  S01["S-01 domain"] --> S03["S-03 The driven port operations.BackupStore"]
  S01["S-01 domain"] --> S04["S-04 The driven port operations.LogStore, i"]
  S01["S-01 domain"] --> S05["S-05 The driven port operations.Alerts, its"]
  S01["S-01 domain"] --> S06["S-06 The driven port operations.Events, its"]
  S02 --> S07["S-07 use case on fakes"]
  S03 --> S07["S-07 use case on fakes"]
  S04 --> S07["S-07 use case on fakes"]
  S05 --> S07["S-07 use case on fakes"]
  S06 --> S07["S-07 use case on fakes"]
  S07 --> S08["S-08 acceptance on fakes"]
  S08 --> S09["S-09 store"]
  S09 --> S15
  S08 --> S10["S-10 backup-store"]
  S10 --> S15
  S08 --> S11["S-11 alerts"]
  S11 --> S15
  S08 --> S12["S-12 messaging"]
  S12 --> S15
  S08 --> S13["S-13 console/operator"]
  S13 --> S15
  S08 --> S14["S-14 node-agent"]
  S14 --> S15
  S15["S-15 wiring, end to end"]
  classDef blocked fill:#eee,stroke:#999,color:#666
  class S09,S10,S11,S12,S13,S14,S15 blocked
```

## Patterns we use

### Lease

**Pattern:** Lease
**Problem:** the active role of a node must end by itself when its heartbeats stop, so two nodes never both act as active
**Candidates:** a flag set once, which a stalled node would keep
**Chosen:** Lease: the active role is held for the failover time and renewed by heartbeats; a fencing epoch refuses the old node's writes
**Look out for:** the clock on each node: the lease is measured by the holder's partner, not by the holder

```mermaid
flowchart LR
  Hb["heartbeats"] --> L["lease renewed"]
  L -- stops --> T["standby takes over, new epoch"]
```


## Practices we follow

### One convention, enforced by tools

**Practice:** the project's style and naming rules are written down and checked by a formatter or linter before each commit
**Bad practice it prevents:** style drift across seven services built by different people, and arguments about style in review
**Where it applies:** every planned step, S-01, S-02, S-03, S-04, S-05, S-06, S-07, S-08
**Source:** Software Sustainability Institute, "Writing readable source code", https://www.software.ac.uk/guide/writing-readable-source-code, as recorded in VBench's practices library (read 2026-12-08); not opened again in this run, which had no web access. Quote: "The golden rule is to be consistent"
**Trade-off:** the tool's rules apply even where we would have chosen otherwise

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does
**Bad practice it prevents:** safety decisions (a margin, a fail-safe default, a refused move) whose reason is lost, so a later change undoes them
**Where it applies:** every planned step, S-01, S-02, S-03, S-04, S-05, S-06, S-07, S-08
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", as recorded in VBench's practices library (read 2026-12-08); not opened again in this run. Quote: "Why certain design or implementation decisions were adopted"
**Trade-off:** a little more writing for each decision; each such comment names its RULE- or OPEN- ID

## The steps

### S-01 The domain: Node and FailoverPolicy: take over without loss (RULE-014), refuse taking an active node out

**Why:** The rules are the part most likely to be wrong and the cheapest to test: they call nothing, so they come first.

**Where it sits:** operations · core. It calls no port.

**What we do:**

1. Write a failing unit test in `tests/unit/` for each criterion this step proves, against `Node`, `FailoverPolicy` alone, with no port.
2. Make it pass with the smallest code in the hexagon's core, naming the RULE- it guards in a comment that says why.
3. Refactor: each refused move returns `Refused(code, message)` with the code and words from the concept's lifecycle table.

**Test level:** unit, because the core calls nothing and its rules are tested alone.

**Check it:** AC-014-05, AC-014-07.

**You should see:** each test green, and a refused move answering with the exact words the criterion quotes.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-014): the domain: node and failoverpolicy: take over without loss 

What was missing: the domain: node and failoverpolicy: take over without loss (rule-014), refuse t. Now it is tested.

Refs: UC-014, AC-014-05, AC-014-07
```

**Next:** S-02, The driven port `operations.NodeStore`, its fake adapter and its contr.

### S-02 The driven port `operations.NodeStore`, its fake adapter and its contract suite

**Why:** The use case calls `operations.NodeStore`, so the port and a trustworthy fake must exist before it.

**Where it sits:** operations · port `operations.NodeStore` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `operations.NodeStore` in `operations/ports/` with `find(nodeId)`, `all()`, `save(node)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures, for
   every store a backup covers, the payroll store among them (crew duties, staff pay details, pay runs: FR-053, CR-001).
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-014-01, AC-014-06, AC-014-08, AC-014-10.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-014): the driven port `operations.nodestore`, its fake adapter and

What was missing: the driven port `operations.nodestore`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-014, AC-014-01, AC-014-06, AC-014-08, AC-014-10
```

**Next:** S-03, The driven port `operations.BackupStore`, its fake adapter and its con.

### S-03 The driven port `operations.BackupStore`, its fake adapter and its contract suite

**Why:** The use case calls `operations.BackupStore`, so the port and a trustworthy fake must exist before it.

**Where it sits:** operations · port `operations.BackupStore` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `operations.BackupStore` in `operations/ports/` with `latest()`, `load(backupId)`, `keep(backup)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-014-01, AC-014-06, AC-014-08, AC-014-10.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-014): the driven port `operations.backupstore`, its fake adapter a

What was missing: the driven port `operations.backupstore`, its fake adapter and its contract suit. Now it is tested.

Refs: UC-014, AC-014-01, AC-014-06, AC-014-08, AC-014-10
```

**Next:** S-04, The driven port `operations.LogStore`, its fake adapter and its contra.

### S-04 The driven port `operations.LogStore`, its fake adapter and its contract suite

**Why:** The use case calls `operations.LogStore`, so the port and a trustworthy fake must exist before it.

**Where it sits:** operations · port `operations.LogStore` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `operations.LogStore` in `operations/ports/` with `append(entry)`, `between(from, to)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-014-08, AC-014-10.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-014): the driven port `operations.logstore`, its fake adapter and 

What was missing: the driven port `operations.logstore`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-014, AC-014-08, AC-014-10
```

**Next:** S-05, The driven port `operations.Alerts`, its fake adapter and its contract.

### S-05 The driven port `operations.Alerts`, its fake adapter and its contract suite

**Why:** The use case calls `operations.Alerts`, so the port and a trustworthy fake must exist before it.

**Where it sits:** operations · port `operations.Alerts` (call). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `operations.Alerts` in `operations/ports/` with `alert(message)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-014-02, AC-014-07.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-014): the driven port `operations.alerts`, its fake adapter and it

What was missing: the driven port `operations.alerts`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-014, AC-014-02, AC-014-07
```

**Next:** S-06, The driven port `operations.Events`, its fake adapter and its contract.

### S-06 The driven port `operations.Events`, its fake adapter and its contract suite

**Why:** The use case calls `operations.Events`, so the port and a trustworthy fake must exist before it.

**Where it sits:** operations · port `operations.Events` (event). It reaches another hexagon only through this declared port.

**What we do:**

1. Declare `operations.Events` in `operations/ports/` with `publish(event)`.
2. Write its contract suite in `tests/contract/`: what every adapter of this port must do, including its failures.
3. Write the fake adapter (in memory) and run the suite against it.

**Test level:** contract, because one suite runs against the fake here and against the real adapter in its own step.

**Check it:** AC-014-01.

**You should see:** the contract suite green against the fake.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-014): the driven port `operations.events`, its fake adapter and it

What was missing: the driven port `operations.events`, its fake adapter and its contract suite. Now it is tested.

Refs: UC-014, AC-014-01
```

**Next:** S-07, The use case `KeepRunningService` behind `operations.Heartbeat`, `oper.

### S-07 The use case `KeepRunningService` behind `operations.Heartbeat`, `operations.NodeHealth`, `operations.Restore`, `operations.Log`, on the fakes

**Why:** It calls the ports made before, so it comes after them; on fakes, each criterion runs in milliseconds.

**Where it sits:** operations · core, behind `operations.Heartbeat`, `operations.NodeHealth`, `operations.Restore`, `operations.Log`.

**What we do:**

1. Write a failing unit test per criterion in `tests/unit/`, calling `KeepRunningService` with the fakes from the steps before.
2. Make it pass: the service only orchestrates; each decision stays in the domain.
3. Name the use case in the service's docstring: `Realises UC-014`.

**Test level:** unit, because the use case is core code tested on fakes.

**Check it:** AC-014-01, AC-014-02, AC-014-03, AC-014-04, AC-014-05, AC-014-06, AC-014-07, AC-014-08, AC-014-10.

**You should see:** each criterion's test green on the fakes, with the refusals and the events the criteria name.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-014): the use case `keeprunningservice` behind `operations.heartbe

What was missing: the use case `keeprunningservice` behind `operations.heartbeat`, `operations.nod. Now it is tested.

Refs: UC-014, AC-014-01, AC-014-02, AC-014-03, AC-014-04
```

**Next:** S-08, Each criterion through the driving port, on the fakes.

### S-08 Each criterion through the driving port, on the fakes

**Why:** It proves each criterion as the person would see it, before any technology is chosen.

**Where it sits:** operations · composition with the fake adapters.

**What we do:**

1. Write one test per criterion in `tests/acceptance/`, in the words of [UC-014.feature](UC-014.feature), that drives the driving port.
2. Wire the fakes in a test composition root; no real adapter yet.
3. Run the whole suite.

**Test level:** acceptance, because each test is a criterion.

**Check it:** AC-014-01, AC-014-02, AC-014-03, AC-014-04, AC-014-05, AC-014-06, AC-014-07, AC-014-08, AC-014-10.

**You should see:** every scenario of the feature file green, but for the timing and accuracy ones left to the system step.

**If it does not work:** read the failing criterion again against the use case page; if the page is wrong, stop and
raise a CR, do not bend the test. If it is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-014): each criterion through the driving port, on the fakes

What was missing: each criterion through the driving port, on the fakes. Now it is tested.

Refs: UC-014, AC-014-01, AC-014-02, AC-014-03, AC-014-04
```

**Next:** S-09, The real adapter `store` (outbound) for `operations.NodeStore`, `opera.

### S-09 The real adapter `store` (outbound) for `operations.NodeStore`, `operations.LogStore`

**Blocked.** The technology of `store` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** operations · adapter `adapters/outbound/store`. It implements `operations.NodeStore`, `operations.LogStore` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-014-01, AC-014-06, AC-014-08, AC-014-10.

**Next:** S-10, The real adapter `backup-store` (outbound) for `operations.BackupStore.

### S-10 The real adapter `backup-store` (outbound) for `operations.BackupStore`

**Blocked.** The technology of `backup-store` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-016. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** operations · adapter `adapters/outbound/backup-store`. It implements `operations.BackupStore` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-014-01, AC-014-06, AC-014-08, AC-014-10.

**Next:** S-11, The real adapter `alerts` (outbound) for `operations.Alerts`.

### S-11 The real adapter `alerts` (outbound) for `operations.Alerts`

**Blocked.** The technology of `alerts` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-016. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** operations · adapter `adapters/outbound/alerts`. It implements `operations.Alerts` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-014-02, AC-014-07.

**Next:** S-12, The real adapter `messaging` (outbound) for `operations.Events`.

### S-12 The real adapter `messaging` (outbound) for `operations.Events`

**Blocked.** The technology of `messaging` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** operations · adapter `adapters/outbound/messaging`. It implements `operations.Events` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-014-01.

**Next:** S-13, The real adapter `console/operator` (inbound) for `operations.NodeHeal.

### S-13 The real adapter `console/operator` (inbound) for `operations.NodeHealth`, `operations.Restore`, `operations.Log`

**Blocked.** The technology of `console/operator` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for console/*. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** operations · adapter `adapters/inbound/console/operator`. It implements `operations.NodeHealth`, `operations.Restore`, `operations.Log` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-014-01, AC-014-08, AC-014-10.

**Next:** S-14, The real adapter `node-agent` (inbound) for `operations.Heartbeat`.

### S-14 The real adapter `node-agent` (inbound) for `operations.Heartbeat`

**Blocked.** The technology of `node-agent` is not chosen: it is in Choices still open on the
[hexagons page](../../architecture/hexagons.md), waiting for OPEN-004. This step is not planned in detail until its
`/vbench:adr` is accepted, so the choice is made on purpose rather than during the build (assumed: later).

**Where it sits:** operations · adapter `adapters/inbound/node-agent`. It implements `operations.Heartbeat` and nothing else.

**Test level:** integration, because a real adapter talks to a real outside part; for a driven port it runs the same
contract suite as the fake did.

**Check it, once unblocked:** AC-014-01, AC-014-02, AC-014-03, AC-014-07.

**Next:** S-15, The wiring in the composition root, and each criterion end to end on t.

### S-15 The wiring in the composition root, and each criterion end to end on the real adapters

**Blocked** until every real adapter step of this plan is done. The timing and accuracy criteria (AC-014-09) are proved only here, on the real parts and the test rig.

**Where it sits:** operations · composition root, which picks the real adapters for each port.

**Test level:** system, because the criteria must hold with the real adapters and the standby node in place.

**Check it, once unblocked:** AC-014-01, AC-014-02, AC-014-03, AC-014-04, AC-014-05, AC-014-06, AC-014-07, AC-014-08, AC-014-10, AC-014-09, each by a test in `tests/e2e` named with its ID.

**Next:** the log, then `/vbench:verify`.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done
only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-014 and its criteria approved by a person: **open**, they are draft |
| D2 Structure | the `operations` hexagon; its ports are on [the hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its four diagrams in [diagrams/](diagrams/) |
| D4 Code | S-07: behind `operations.Heartbeat`, `operations.NodeHealth`, `operations.Restore`, `operations.Log`, the service naming `Realises UC-014` |
| D5 Unit and integration | S-01, S-02, S-03, S-04, S-05, S-06, S-07, S-09, S-10, S-11, S-12, S-13, S-14 |
| D6 System | S-15 (blocked), with S-08 on the fakes before it |
| D7 Static | lint, types and the whole suite green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-15 |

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
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-014 on this plan? | yes | not asked: no one to answer; left as proposed |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: approve this plan again, with S-03 covering the payroll store? | yes | not asked: left as proposed |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-09 blocked`, 2026-12-25. Why: the technology of `store` is in Choices still open, waiting for OPEN-004.
- `S-10 blocked`, 2026-12-25. Why: the technology of `backup-store` is in Choices still open, waiting for OPEN-016.
- `S-11 blocked`, 2026-12-25. Why: the technology of `alerts` is in Choices still open, waiting for OPEN-016.
- `S-12 blocked`, 2026-12-25. Why: the technology of `messaging` is in Choices still open, waiting for OPEN-004.
- `S-13 blocked`, 2026-12-25. Why: the technology of `console/operator` is in Choices still open, waiting for console/*.
- `S-14 blocked`, 2026-12-25. Why: the technology of `node-agent` is in Choices still open, waiting for OPEN-004.
- `S-15 blocked`, 2026-12-25. Why: it needs the real adapters of the blocked steps before it.
- `CR-001`, 2026-12-25, approved by assumed yes. What changed: FR-043 and NFR-008 are replaced by FR-053 and NFR-023, so backups and restores also cover the payroll store (crew duties, staff pay details, pay runs); AC-014-06 gains a payroll row and AC-014-10 names the payroll data. S-03's contract suite covers every store a backup covers; S-08, S-10 and S-15 prove the changed criteria as before. The plan is back to proposed until its use case is approved again. See [CR-001](../../changes/CR-001-payroll.md).
