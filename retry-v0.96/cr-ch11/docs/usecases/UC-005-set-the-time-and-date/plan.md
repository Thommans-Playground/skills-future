# Plan: UC-005 Set the time and date

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-005-set-the-time-and-date` (lower case), made once the plan is approved.
**Proves:** AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05 (from [UC-005.feature](UC-005.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. Steps marked `blocked` wait for
a technology choice (an ADR): their reason is in the log at the bottom.

## What we are building, and why

Afterwards the maintainer sets the clock at the keypad, and the 24-hour window and the rain window follow the new time. It realises FR-010, FR-005, FR-006 and FR-017 from REQ-004, REQ-002 and REQ-011.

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
- What was trimmed before writing steps: no calendar library beyond the language's own date check.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Date check and the window re-cut | weather · core | unit | AC-005-02, AC-005-04, AC-005-05 | planned |
| S-02 | Setting the clock through its port | weather · `weather.ClockPort` | contract | AC-005-01 | planned |
| S-03 | The clock-setting flow and its time-out, on fakes | weather · core, `weather.KeyInput`, `weather.Tick` | unit | AC-005-01, AC-005-03 | planned |
| S-04 | The real clock adapter's set | weather · `adapters/outbound/clock` | integration | AC-005-01 | blocked |
| S-05 | Wiring and every criterion end to end | weather · composition | acceptance | AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05 | blocked |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 Date check and the window re-c"] --> S03["S-03 the use case on fakes"]
  S02["S-02 ports and fakes"] --> S03
  S03 --> S04["S-04 real adapters (blocked)"]
  S04 --> S05["S-05 wiring, end to end (blocked)"]
```

## Patterns we use

### State (the keypad modes)

**Pattern:** State (VBench pattern library, behavioural patterns).
**Problem:** the same keys mean different things in each KeypadMode, and four use cases share them; this plan adds the `SettingClock` handler.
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

### S-01 Date check and the window re-cut

**Why:** Whether a date exists and how the window follows a moved clock are core rules and call nothing.

**Where it sits:** weather · core (`DailyExtremes.roll`, `RainfallTotal.roll`, the date check in `SetClockService`).

**What we do:**

1. Write failing tests: 2027-04-31, 2027-02-29 and 2026-11-31 are refused (AC-005-02).
2. Test `DailyExtremes.roll(newTime)` for the three rows of AC-005-04.
3. Test `RainfallTotal.roll(newTime)`: 3.0 mm at 05:00 on 2026-12-25 is gone at 2026-12-26 06:00 (AC-005-05).

**Test level:** unit: pure core logic, no ports.

**Check it:** AC-005-02, AC-005-04, AC-005-05 pass at unit level; proved at integration in the wiring step.

**You should see:** Seven tests green.

**If it does not work:** If a leap day is refused in 2028, check the leap-year rule.

**Commit:**

```text
feat(UC-005): check dates and re-cut the window when the clock moves

RULE-003 against a moved clock.

Refs: UC-005, AC-005-02, AC-005-04, AC-005-05, CR-001
```

**Next:** S-02, Setting the clock through its port.

### S-02 Setting the clock through its port

**Why:** The clock is set only through its port.

**Where it sits:** weather · ports `weather.ClockPort`, already declared by UC-001's plan where named there; this step adds the operations this use case needs, in the hexagon's `ports/`.

**What we do:**

1. Add `set(time)` to the clock contract; the fake clock takes it.

**Test level:** contract: each port's suite runs against its fake here and against the real adapter later.

**Check it:** The contract suites pass on the fakes.

**You should see:** Green suite on the fake clock.

**If it does not work:** If a fake needs behaviour the real device cannot give, the port is wrong: raise it before going on.

**Commit:**

```text
feat(UC-005): let the clock port set the time

The time has one source (the time mechanism).

Refs: UC-005, AC-005-01
```

**Next:** S-03, The clock-setting flow and its time-out, on fakes.

### S-03 The clock-setting flow and its time-out, on fakes

**Why:** Now the use case through the shared keypad controller.

**Where it sits:** weather · core (`SetClockService`), driving port `weather.KeyInput`, `weather.Tick`.

**What we do:**

1. Add the `SettingClock` handler: fields, step, next, commit, expire.
2. Test the key sequence of AC-005-01 and the cancel and time-out of AC-005-03.

**Test level:** unit: the use case on fakes.

**Check it:** AC-005-01, AC-005-03 pass on fakes.

**You should see:** The fake clock reads the new time; the fake display shows it within a second.

**If it does not work:** If the window is not re-cut, the commit skipped `roll`.

**Commit:**

```text
feat(UC-005): set the time and date at the keypad

FR-010.

Refs: UC-005, AC-005-01, AC-005-03
```

**Next:** S-04, The real clock adapter's set.

### S-04 The real clock adapter's set

**Why:** The real devices this use case touches, each through the contract suite its fake already passes.

**Where it sits:** weather · adapters `adapters/outbound/clock`.

**What we do:**

1. Once their ADRs are accepted, build or extend these adapters: the clock adapter (setting the time).
2. Run the contract suites against each.

**Test level:** integration: each real adapter through its contract suite.

**Check it:** The suites pass on each real adapter.

**You should see:** Green contract suites on the real devices.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-005): let the clock adapter set the time

Every device behind its own adapter (NFR-006).

Refs: UC-005, AC-005-01
```

**Next:** S-05, Wiring and every criterion end to end.

### S-05 Wiring and every criterion end to end

**Why:** At C2 each criterion must be proved at integration level or higher; this step runs them all on the wired station.

**Where it sits:** weather · composition root: the one place that wires adapters to ports.

**What we do:**

1. Wire the adapters to the ports in the composition root, beside UC-001's wiring.
2. Write one acceptance test per criterion, named `test_ac_005_NN_...`, in `tests/acceptance`.

**Test level:** acceptance: each criterion on the wired station.

**Check it:** All 5 criteria pass.

**You should see:** 5 green acceptance tests.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-005): wire and prove UC-005 end to end

Proves each criterion at the level C2 asks.

Refs: UC-005, AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05
```

**Next:** the log, then `/vbench:verify` once the blocked steps are unblocked and built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-005 and its criteria approved by a person: **not yet** (draft) |
| D2 Structure | the weather hexagon; every port used is on the hexagons page already |
| D3 Design | the use case's Analysis and Design sections and its six diagrams |
| D4 Code | S-01, S-03: behind the weather hexagon's ports, each class naming `Realises UC-005` |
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
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-005 on this plan? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: Gate 2: run /vbench:review-usecase UC-005 on the changed plan? | yes | assumed: no (no one could run or pay for it in this trial) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-04 blocked`, 2026-12-25. The clock adapter (setting the time): no technology chosen (Choices still open on the hexagons page). `/vbench:adr` offered, not started.
- `S-05 blocked`, 2026-12-25. The wiring needs the real adapters of S-04, and UC-001's wiring (its S-08).
- `CR-001`, 2026-12-25, approved (assumed yes). Rainfall: setting the clock also re-cuts RainfallTotal (UC-001's S-09); S-01 adds AC-005-05 and S-05 proves AC-005-01 to AC-005-05. The plan is back to proposed for approval. See [CR-001](../../changes/CR-001-add-rainfall.md).
