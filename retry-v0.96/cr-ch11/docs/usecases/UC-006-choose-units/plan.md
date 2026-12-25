# Plan: UC-006 Choose units

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-006-choose-units` (lower case), made once the plan is approved.
**Proves:** AC-006-01, AC-006-02, AC-006-03, AC-006-04 (from [UC-006.feature](UC-006.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. Steps marked `blocked` wait for
a technology choice (an ADR): their reason is in the log at the bottom.

## What we are building, and why

Afterwards the watcher switches between metric and imperial, and the choice survives a power cut. Rainfall follows the same choice, millimetres or inches. It realises FR-011 and FR-013 from REQ-006, REQ-008 and REQ-011.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: **not yet**, they are all draft. Do not start the build until they and this
  use case are approved.
- The use cases it needs are done, from its `needs:` line: UC-002 (and UC-003's keypad controller).
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **no**. Every adapter is in Choices still open on
  [the hexagons page](../../architecture/hexagons.md#choices-still-open); its steps are `blocked` until `/vbench:adr`
  decides it. The steps on the core, the ports and their fakes can go ahead.
- No new service is needed: the station is one program, the [weather hexagon](../../architecture/hexagons.md#weather).
- What was trimmed before writing steps: no per-measurement unit choice: one setting for all (Asked).

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Units conversion and StationSettings | weather · core | unit | AC-006-01, AC-006-03 | planned |
| S-02 | Saving StationSettings | weather · `weather.StorePort` | contract | AC-006-04 | planned |
| S-03 | The units flow and its time-out, on fakes | weather · core, `weather.KeyInput`, `weather.Tick` | unit | AC-006-01, AC-006-02, AC-006-04 | planned |
| S-04 | The real store adapter for settings | weather · `adapters/outbound/store` | integration | AC-006-04 | blocked |
| S-05 | Wiring and every criterion end to end | weather · composition | acceptance | AC-006-01, AC-006-02, AC-006-03, AC-006-04 | blocked |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 Units conversion and StationSe"] --> S03["S-03 the use case on fakes"]
  S02["S-02 ports and fakes"] --> S03
  S03 --> S04["S-04 real adapters (blocked)"]
  S04 --> S05["S-05 wiring, end to end (blocked)"]
```

## Patterns we use

### State (the keypad modes)

**Pattern:** State (VBench pattern library, behavioural patterns).
**Problem:** the same keys mean different things in each KeypadMode, and four use cases share them; this plan adds the `ChoosingUnits` handler.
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

### S-01 Units conversion and StationSettings

**Why:** Conversion and the record of the choice are core logic and call nothing.

**Where it sits:** weather · core (aggregate root `StationSettings`, value object `Units`).

**What we do:**

1. Write failing tests from AC-006-01: 20.0 °C is 68.0 °F, 1013.2 hPa is 29.92 inHg, 36 km/h is 22 mph, 12.7 mm is 0.50 in.
2. Test that switching back and forth leaves stored values unchanged (AC-006-03, RULE-007).

**Test level:** unit: pure core logic, no ports.

**Check it:** AC-006-01, AC-006-03 pass at unit level; proved at integration in the wiring step.

**You should see:** Conversion table green.

**If it does not work:** If a stored value changes, the conversion runs on the way in: move it to `format`.

**Commit:**

```text
feat(UC-006): convert values to the chosen units

RULE-007.

Refs: UC-006, AC-006-01, AC-006-03, CR-001
```

**Next:** S-02, Saving StationSettings.

### S-02 Saving StationSettings

**Why:** The choice is saved at once on `ENTER`.

**Where it sits:** weather · ports `weather.StorePort`, already declared by UC-001's plan where named there; this step adds the operations this use case needs, in the hexagon's `ports/`.

**What we do:**

1. Add saving StationSettings whole to the store contract.

**Test level:** contract: each port's suite runs against its fake here and against the real adapter later.

**Check it:** The contract suites pass on the fakes.

**You should see:** Green suite on the fake store.

**If it does not work:** If a fake needs behaviour the real device cannot give, the port is wrong: raise it before going on.

**Commit:**

```text
feat(UC-006): save the station settings whole

FR-013.

Refs: UC-006, AC-006-04
```

**Next:** S-03, The units flow and its time-out, on fakes.

### S-03 The units flow and its time-out, on fakes

**Why:** Now the use case through the shared keypad controller.

**Where it sits:** weather · core (`ChooseUnitsService`), driving port `weather.KeyInput`, `weather.Tick`.

**What we do:**

1. Add the `ChoosingUnits` handler: begin, toggle, commit, expire.
2. Test the key sequence of AC-006-01, the cancel and time-out of AC-006-02, the save of AC-006-04.

**Test level:** unit: the use case on fakes.

**Check it:** AC-006-01, AC-006-02, AC-006-04 pass on fakes.

**You should see:** The next fake report is in the new units.

**If it does not work:** If a report mixes units, the change lands mid-job: move it between jobs.

**Commit:**

```text
feat(UC-006): choose units at the keypad

FR-011.

Refs: UC-006, AC-006-01, AC-006-02, AC-006-04
```

**Next:** S-04, The real store adapter for settings.

### S-04 The real store adapter for settings

**Why:** The real devices this use case touches, each through the contract suite its fake already passes.

**Where it sits:** weather · adapters `adapters/outbound/store`.

**What we do:**

1. Once their ADRs are accepted, build or extend these adapters: the store adapter (settings record).
2. Run the contract suites against each.

**Test level:** integration: each real adapter through its contract suite.

**Check it:** The suites pass on each real adapter.

**You should see:** Green contract suites on the real devices.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-006): store the settings record

Every device behind its own adapter (NFR-006).

Refs: UC-006, AC-006-04
```

**Next:** S-05, Wiring and every criterion end to end.

### S-05 Wiring and every criterion end to end

**Why:** At C2 each criterion must be proved at integration level or higher; this step runs them all on the wired station.

**Where it sits:** weather · composition root: the one place that wires adapters to ports.

**What we do:**

1. Wire the adapters to the ports in the composition root, beside UC-001's wiring.
2. Write one acceptance test per criterion, named `test_ac_006_NN_...`, in `tests/acceptance`.

**Test level:** acceptance: each criterion on the wired station.

**Check it:** All 4 criteria pass.

**You should see:** 4 green acceptance tests.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-006): wire and prove UC-006 end to end

Proves each criterion at the level C2 asks.

Refs: UC-006, AC-006-01, AC-006-02, AC-006-03, AC-006-04
```

**Next:** the log, then `/vbench:verify` once the blocked steps are unblocked and built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-006 and its criteria approved by a person: **not yet** (draft) |
| D2 Structure | the weather hexagon; every port used is on the hexagons page already |
| D3 Design | the use case's Analysis and Design sections and its six diagrams |
| D4 Code | S-01, S-03: behind the weather hexagon's ports, each class naming `Realises UC-006` |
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
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-006 on this plan? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: Gate 2: run /vbench:review-usecase UC-006 on the changed plan? | yes | assumed: no (no one could run or pay for it in this trial) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-04 blocked`, 2026-12-25. The store adapter (settings record): no technology chosen (Choices still open on the hexagons page). `/vbench:adr` offered, not started.
- `S-05 blocked`, 2026-12-25. The wiring needs the real adapters of S-04, and UC-001's wiring (its S-08).
- `CR-001`, 2026-12-25, approved (assumed yes). Rainfall: S-01's conversion table gains millimetres to inches (AC-006-01 changed); no step is added. The plan is back to proposed for approval. See [CR-001](../../changes/CR-001-add-rainfall.md).
