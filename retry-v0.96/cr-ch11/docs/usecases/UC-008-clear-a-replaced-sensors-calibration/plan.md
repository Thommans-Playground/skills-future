# Plan: UC-008 Clear a replaced sensor's calibration

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-008-clear-a-replaced-sensors-calibration` (lower case), made once the plan is approved.
**Proves:** AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05 (from [UC-008.feature](UC-008.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. Steps marked `blocked` wait for
a technology choice (an ADR): their reason is in the log at the bottom.

## What we are building, and why

Afterwards the maintainer clears a replaced sensor's correction at the keypad, so the new device starts clean. It realises FR-015 and FR-013 from REQ-010 and REQ-011.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: **not yet**, they are all draft. Do not start the build until they and this
  use case are approved.
- The use cases it needs are done, from its `needs:` line: UC-004.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **no**. Every adapter is in Choices still open on
  [the hexagons page](../../architecture/hexagons.md#choices-still-open); its steps are `blocked` until `/vbench:adr`
  decides it. The steps on the core, the ports and their fakes can go ahead.
- No new service is needed: the station is one program, the [weather hexagon](../../architecture/hexagons.md#weather).
- What was trimmed before writing steps: no new adapter: the store adapter from UC-004 serves.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Sensor.clearCalibration | weather · core | unit | AC-008-01, AC-008-03, AC-008-05 | planned |
| S-02 | Saving the cleared Sensor | weather · `weather.StorePort` | contract | AC-008-04 | planned |
| S-03 | The clear flow and its time-out, on fakes | weather · core, `weather.KeyInput`, `weather.Tick` | unit | AC-008-01, AC-008-02, AC-008-04 | planned |
| S-04 | The real store adapter, unchanged | weather · `adapters/outbound/store` | integration | AC-008-04 | blocked |
| S-05 | Wiring and every criterion end to end | weather · composition | acceptance | AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05 | blocked |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 Sensor.clearCalibration"] --> S03["S-03 the use case on fakes"]
  S02["S-02 ports and fakes"] --> S03
  S03 --> S04["S-04 real adapters (blocked)"]
  S04 --> S05["S-05 wiring, end to end (blocked)"]
```

## Patterns we use

### State (the keypad modes)

**Pattern:** State (VBench pattern library, behavioural patterns).
**Problem:** the same keys mean different things in each KeypadMode, and four use cases share them; this plan adds the clear question to `Calibrating`.
**Candidates:** an `if` on a mode flag in every handler (each use case re-decides what a key means); one controller
that hands each key to the handler of the current mode.
**Chosen:** the controller and KeypadMode, because a key can then mean only one thing at a time, and a key with no
meaning is ignored in one place (AC-003-04).
**Look out for:** a handler that changes the mode without going through `KeypadMode.show()`.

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

### S-01 Sensor.clearCalibration

**Why:** Dropping the Calibration and going back to `Unchecked` is a Sensor rule and calls nothing.

**Where it sits:** weather · core (aggregate root `Sensor`).

**What we do:**

1. Write failing tests: after clearing, raw 22.0 °C gives 22.0 °C (AC-008-01); a `Failed` Sensor can be cleared and becomes `Unchecked` (AC-008-03); a cleared rain gauge counts a tip as 0.254 mm (AC-008-05).

**Test level:** unit: pure core logic, no ports.

**Check it:** AC-008-01, AC-008-03, AC-008-05 pass at unit level; proved at integration in the wiring step.

**You should see:** Three tests green.

**If it does not work:** If the state stays `Failed`, the move to `Unchecked` is missing from `clearCalibration`.

**Commit:**

```text
feat(UC-008): clear a sensor's calibration

FR-015.

Refs: UC-008, AC-008-01, AC-008-03, AC-008-05, CR-001
```

**Next:** S-02, Saving the cleared Sensor.

### S-02 Saving the cleared Sensor

**Why:** The cleared Sensor is saved at once.

**Where it sits:** weather · ports `weather.StorePort`, already declared by UC-001's plan where named there; this step adds the operations this use case needs, in the hexagon's `ports/`.

**What we do:**

1. Reuse the Sensor save from UC-004's plan; add a contract case for a record with no Calibration.

**Test level:** contract: each port's suite runs against its fake here and against the real adapter later.

**Check it:** The contract suites pass on the fakes.

**You should see:** Green suite on the fake store.

**If it does not work:** If a fake needs behaviour the real device cannot give, the port is wrong: raise it before going on.

**Commit:**

```text
feat(UC-008): save a sensor with no calibration

FR-013.

Refs: UC-008, AC-008-04
```

**Next:** S-03, The clear flow and its time-out, on fakes.

### S-03 The clear flow and its time-out, on fakes

**Why:** Now the use case: `MODE` in `Calibrating` asks, `ENTER` clears.

**Where it sits:** weather · core (`ClearCalibrationService`), driving port `weather.KeyInput`, `weather.Tick`.

**What we do:**

1. Add the clear question to the `Calibrating` handler.
2. Test the sequence of AC-008-01, the cancel and time-out of AC-008-02, the save of AC-008-04.

**Test level:** unit: the use case on fakes.

**Check it:** AC-008-01, AC-008-02, AC-008-04 pass on fakes.

**You should see:** The fake store holds a Sensor with no Calibration.

**If it does not work:** If `ENTER` calibrates instead of clearing, the handler did not switch to the question.

**Commit:**

```text
feat(UC-008): clear a replaced sensor's calibration at the keypad

FR-015.

Refs: UC-008, AC-008-01, AC-008-02, AC-008-04
```

**Next:** S-04, The real store adapter, unchanged.

### S-04 The real store adapter, unchanged

**Why:** The real devices this use case touches, each through the contract suite its fake already passes.

**Where it sits:** weather · adapters `adapters/outbound/store`.

**What we do:**

1. Once their ADRs are accepted, build or extend these adapters: the store adapter (shared with UC-004).
2. Run the contract suites against each.

**Test level:** integration: each real adapter through its contract suite.

**Check it:** The suites pass on each real adapter.

**You should see:** Green contract suites on the real devices.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-008): prove clearing on the real store

Every device behind its own adapter (NFR-006).

Refs: UC-008, AC-008-04
```

**Next:** S-05, Wiring and every criterion end to end.

### S-05 Wiring and every criterion end to end

**Why:** At C2 each criterion must be proved at integration level or higher; this step runs them all on the wired station.

**Where it sits:** weather · composition root: the one place that wires adapters to ports.

**What we do:**

1. Wire the adapters to the ports in the composition root, beside UC-001's wiring.
2. Write one acceptance test per criterion, named `test_ac_008_NN_...`, in `tests/acceptance`.

**Test level:** acceptance: each criterion on the wired station.

**Check it:** All 5 criteria pass.

**You should see:** 5 green acceptance tests.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-008): wire and prove UC-008 end to end

Proves each criterion at the level C2 asks.

Refs: UC-008, AC-008-01, AC-008-02, AC-008-03, AC-008-04, AC-008-05
```

**Next:** the log, then `/vbench:verify` once the blocked steps are unblocked and built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-008 and its criteria approved by a person: **not yet** (draft) |
| D2 Structure | the weather hexagon; every port used is on the hexagons page already |
| D3 Design | the use case's Analysis and Design sections and its six diagrams |
| D4 Code | S-01, S-03: behind the weather hexagon's ports, each class naming `Realises UC-008` |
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
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-008 on this plan? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: Gate 2: run /vbench:review-usecase UC-008 on the changed plan? | yes | assumed: no (no one could run or pay for it in this trial) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-04 blocked`, 2026-12-25. The store adapter (shared with uc-004): no technology chosen (Choices still open on the hexagons page). `/vbench:adr` offered, not started.
- `S-05 blocked`, 2026-12-25. The wiring needs the real adapters of S-04, and UC-001's wiring (its S-08).
- `CR-001`, 2026-12-25, approved (assumed yes). Rainfall: S-01 adds clearing the rain gauge's factor (AC-008-05), and S-05 proves AC-008-01 to AC-008-05. The plan is back to proposed for approval. See [CR-001](../../changes/CR-001-add-rainfall.md).
