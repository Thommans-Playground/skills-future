# Plan: UC-007 Start up the station

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-007-start-up-the-station` (lower case), made once the plan is approved.
**Proves:** AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07 (from [UC-007.feature](UC-007.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. Steps marked `blocked` wait for
a technology choice (an ADR): their reason is in the log at the bottom.

## What we are building, and why

Afterwards the station comes back from a power cut with its calibrations, units, extremes and rainfall, checks every sensor and names a dead one. It realises FR-013, FR-014, FR-017 and FR-021 from REQ-008, REQ-009 and REQ-011.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: **not yet**, they are all draft. Do not start the build until they and this
  use case are approved.
- The use cases it needs are done, from its `needs:` line: UC-001.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **no**. Every adapter is in Choices still open on
  [the hexagons page](../../architecture/hexagons.md#choices-still-open); its steps are `blocked` until `/vbench:adr`
  decides it. The steps on the core, the ports and their fakes can go ahead.
- No new service is needed: the station is one program, the [weather hexagon](../../architecture/hexagons.md#weather).
- What was trimmed before writing steps: no separate boot loader: the program's entry point is the start-up adapter.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Restoring the aggregates | weather · core | unit | AC-007-01, AC-007-02, AC-007-04, AC-007-06, AC-007-07 | planned |
| S-02 | Loading through the store port, and the power-on port | weather · `weather.StorePort`, `weather.PowerOn` | contract | AC-007-01, AC-007-04, AC-007-06 | planned |
| S-03 | The start-up sequence, on fakes | weather · core, `weather.PowerOn` | unit | AC-007-01, AC-007-03, AC-007-05 | planned |
| S-04 | The real start-up adapter and store loading | weather · `adapters/inbound/startup`, `adapters/outbound/store` | integration | AC-007-01 | blocked |
| S-05 | Wiring and every criterion end to end | weather · composition | acceptance | AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07 | blocked |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 Restoring the aggregates"] --> S03["S-03 the use case on fakes"]
  S02["S-02 ports and fakes"] --> S03
  S03 --> S04["S-04 real adapters (blocked)"]
  S04 --> S05["S-05 wiring, end to end (blocked)"]
```

## Patterns we use

No new pattern: start-up is a plain sequence.

## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, comments that restate a formula or a key mapping and go stale, while the reason
(an assumed threshold, an assumed key, OPEN-003 or OPEN-012) is lost.
**Where it applies:** every step that writes code.
**Source:** Software Sustainability Institute, "Writing readable source code", https://www.software.ac.uk/guide/writing-readable-source-code,
as VBench's practices library quotes it (read 2026-12-08 by that library; not opened again here). Quote: "Why certain
design or implementation decisions were adopted"
**Trade-off:** a little more writing at each assumed value.

### One convention, enforced by tools

**Practice:** the style and naming rules are written down and checked by a formatter or linter before each commit.
**Bad practice it prevents:** style drift across six near-identical adapters.
**Where it applies:** every step, before its commit.
**Source:** Software Sustainability Institute, "Writing readable source code", as above. Quote: "The golden rule is to
be consistent."
**Trade-off:** the tool's rules apply even where we would have chosen otherwise.

## The steps

### S-01 Restoring the aggregates

**Why:** Restoring a Sensor, DailyExtremes and StationSettings, and starting each empty, are core rules and call nothing.

**Where it sits:** weather · core (`restore` on `Sensor`, `DailyExtremes`, `RainfallTotal`, `StationSettings`).

**What we do:**

1. Write failing tests: a restored DailyExtremes drops Readings older than 24 hours (AC-007-02).
2. Restore each record; an empty or unreadable record gives no Calibration, empty extremes, empty rainfall, metric (AC-007-04).
3. Restore RainfallTotal: 12.7 mm and a high of 6.35 mm/h at 05:30 are back (AC-007-06); rain older than 24 hours is dropped (AC-007-07).

**Test level:** unit: pure core logic, no ports.

**Check it:** AC-007-01, AC-007-02, AC-007-04, AC-007-06, AC-007-07 pass at unit level; proved at integration in the wiring step.

**You should see:** Restore tests green.

**If it does not work:** If a stale extreme survives, `roll(now)` was not called after `restore`.

**Commit:**

```text
feat(UC-007): restore the saved records at start-up

FR-013.

Refs: UC-007, AC-007-01, AC-007-02, AC-007-04, AC-007-06, AC-007-07, CR-001
```

**Next:** S-02, Loading through the store port, and the power-on port.

### S-02 Loading through the store port, and the power-on port

**Why:** Start-up loads through the store and is started through its own driving port.

**Where it sits:** weather · ports `weather.StorePort`, `weather.PowerOn`, already declared by UC-001's plan where named there; this step adds the operations this use case needs, in the hexagon's `ports/`.

**What we do:**

1. Add `load(kind)` to the store contract, with "never written" and "unreadable" cases, for the rainfall record too (AC-007-06).
2. Declare `weather.PowerOn.start()`.

**Test level:** contract: each port's suite runs against its fake here and against the real adapter later.

**Check it:** The contract suites pass on the fakes.

**You should see:** Green suites on the fake store.

**If it does not work:** If a fake needs behaviour the real device cannot give, the port is wrong: raise it before going on.

**Commit:**

```text
feat(UC-007): load records and declare power-on

Start-up testable from any saved state.

Refs: UC-007, AC-007-01, AC-007-04, AC-007-06, CR-001
```

**Next:** S-03, The start-up sequence, on fakes.

### S-03 The start-up sequence, on fakes

**Why:** Now the use case: load, re-cut, check each sensor, show, start the beat.

**Where it sits:** weather · core (`StartupService`), driving port `weather.PowerOn`.

**What we do:**

1. Build `StartupService.start()`.
2. Test a fake humidity sensor that does not answer gives "CHECK HUM" (AC-007-03), and all answering gives "START OK" and `Normal` (AC-007-05).

**Test level:** unit: the use case on fakes.

**Check it:** AC-007-01, AC-007-03, AC-007-05 pass on fakes.

**You should see:** The fake display shows "START OK"; the Schedule starts.

**If it does not work:** If keys act before step 5, the Schedule started too early.

**Commit:**

```text
feat(UC-007): start up the station

FR-014.

Refs: UC-007, AC-007-01, AC-007-03, AC-007-05
```

**Next:** S-04, The real start-up adapter and store loading.

### S-04 The real start-up adapter and store loading

**Why:** The real devices this use case touches, each through the contract suite its fake already passes.

**Where it sits:** weather · adapters `adapters/inbound/startup`, `adapters/outbound/store`.

**What we do:**

1. Once their ADRs are accepted, build or extend these adapters: the start-up adapter and the store adapter (loading).
2. Run the contract suites against each.

**Test level:** integration: each real adapter through its contract suite.

**Check it:** The suites pass on each real adapter.

**You should see:** Green contract suites on the real devices.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-007): add the start-up adapter

Every device behind its own adapter (NFR-006).

Refs: UC-007, AC-007-01
```

**Next:** S-05, Wiring and every criterion end to end.

### S-05 Wiring and every criterion end to end

**Why:** At C2 each criterion must be proved at integration level or higher; this step runs them all on the wired station.

**Where it sits:** weather · composition root: the one place that wires adapters to ports.

**What we do:**

1. Wire the adapters to the ports in the composition root, beside UC-001's wiring.
2. Write one acceptance test per criterion, named `test_ac_007_NN_...`, in `tests/acceptance`.

**Test level:** acceptance: each criterion on the wired station.

**Check it:** All 7 criteria pass.

**You should see:** 7 green acceptance tests.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-007): wire and prove UC-007 end to end

Proves each criterion at the level C2 asks.

Refs: UC-007, AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07
```

**Next:** the log, then `/vbench:verify` once the blocked steps are unblocked and built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-007 and its criteria approved by a person: **not yet** (draft) |
| D2 Structure | the weather hexagon; every port used is on the hexagons page already |
| D3 Design | the use case's Analysis and Design sections and its six diagrams |
| D4 Code | S-01, S-03: behind the weather hexagon's ports, each class naming `Realises UC-007` |
| D5 Unit and integration | S-01 to S-04 |
| D6 System | S-05: each criterion run end to end |
| D7 Static | lint, types and the whole suite green before each commit |
| D8 Trace | `check.py` and `coverage.py` after the last step |

## Findings and references

None yet: no research was approved for this trial, so no source was opened.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Build the adapters whose technology is still open? | no: block them and offer /vbench:adr | assumed: block them |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-007 on this plan? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: Gate 2: run /vbench:review-usecase UC-007 on the changed plan? | yes | assumed: no (no one could run or pay for it in this trial) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-04 blocked`, 2026-12-25. The start-up adapter and the store adapter (loading): no technology chosen (Choices still open on the hexagons page). `/vbench:adr` offered, not started.
- `S-05 blocked`, 2026-12-25. The wiring needs the real adapters of S-04, and UC-001's wiring (its S-08).
- `CR-001`, 2026-12-25, approved (assumed yes). Rainfall: S-01 restores RainfallTotal and drops old rain; S-02 loads the rainfall record; S-03's sensor check includes the rain gauge's counter (a blocked funnel passes, OPEN-018); S-05 proves AC-007-01 to AC-007-07. The plan is back to proposed for approval. See [CR-001](../../changes/CR-001-add-rainfall.md).
