# Plan: UC-003 Look up a 24-hour high or low

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-003-look-up-a-24-hour-high-or-low` (lower case), made once the plan is approved.
**Proves:** AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08, AC-003-09, AC-003-10, AC-003-11 (from [UC-003.feature](UC-003.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. Steps marked `blocked` wait for
a technology choice (an ADR): their reason is in the log at the bottom.

## What we are building, and why

Afterwards a watcher presses `HIGH` or `LOW` and a measurement key and sees the extreme with its time, or `HIGH` then `RAIN` and sees the highest rain rate with its time. It realises FR-008, FR-020 and NFR-004 from REQ-003 and REQ-011, and it builds the keypad controller every keypad use case shares.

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
- What was trimmed before writing steps: no menu framework: five modes in one table are enough.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | KeypadMode and the extreme lookup text | weather · core | unit | AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-09, AC-003-10, AC-003-11 | planned |
| S-02 | Key input and message line ports | weather · `weather.KeyInput`, `weather.DisplayPort` | contract | AC-003-01, AC-003-06 | planned |
| S-03 | The lookup and its time-outs, on fakes | weather · core, `weather.KeyInput`, `weather.Tick` | unit | AC-003-05, AC-003-06, AC-003-07, AC-003-08 | planned |
| S-04 | The real keypad adapter, and the LCD message line | weather · `adapters/inbound/keypad`, `adapters/outbound/lcd` | integration | AC-003-01, AC-003-04 | blocked |
| S-05 | Wiring and every criterion end to end | weather · composition | acceptance | AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08, AC-003-09, AC-003-10, AC-003-11 | blocked |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 KeypadMode and the extreme loo"] --> S03["S-03 the use case on fakes"]
  S02["S-02 ports and fakes"] --> S03
  S03 --> S04["S-04 real adapters (blocked)"]
  S04 --> S05["S-05 wiring, end to end (blocked)"]
```

## Patterns we use

### State (the keypad modes)

**Pattern:** State (VBench pattern library, behavioural patterns).
**Problem:** the same keys mean different things in each KeypadMode, and four use cases share them.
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

### S-01 KeypadMode and the extreme lookup text

**Why:** The shared keypad controller's rule (which key means what) and the lookup text are core logic, and call nothing.

**Where it sits:** weather · core (value object `KeypadMode`, read of `DailyExtremes.extreme` and `RainfallTotal.rateHigh`).

**What we do:**

1. Write failing tests: in `Normal`, `HIGH` is accepted; `UP`, `DOWN` and `ENTER` are not while a pick is awaited (AC-003-04).
2. Add the moves of the KeypadMode Lifecycle table for `Normal` and `ShowingExtreme`.
3. Format an Extreme as the criteria quote it: "TEMP HIGH 24.1 C 14:32", wind with direction, "NO DATA" (AC-003-01 to AC-003-03).
4. Add `RAIN`: after `HIGH` it shows "RAIN HIGH 6.4 MM/H 03:59" or "RAIN HIGH 0.25 IN/H 03:59", "RAIN HIGH 0.0 MM/H" with no rain and "RAIN HIGH NO DATA" for a gauge failed all day (AC-003-09, AC-003-11); after `LOW` it is ignored (AC-003-10).

**Test level:** unit: pure core logic, no ports.

**Check it:** AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-09, AC-003-10, AC-003-11 pass at unit level; proved at integration in the wiring step.

**You should see:** The KeypadMode table's rows for these two modes green.

**If it does not work:** If a key is accepted in the wrong mode, compare with the Lifecycle table on the KeypadMode page.

**Commit:**

```text
feat(UC-003): add the keypad modes and the lookup text

One controller decides what each key means (keypad modes mechanism).

Refs: UC-003, AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-09, AC-003-10, AC-003-11, CR-001
```

**Next:** S-02, Key input and message line ports.

### S-02 Key input and message line ports

**Why:** The lookup is driven by keys and answers on the message line.

**Where it sits:** weather · ports `weather.KeyInput`, `weather.DisplayPort`, already declared by UC-001's plan where named there; this step adds the operations this use case needs, in the hexagon's `ports/`.

**What we do:**

1. Declare `weather.KeyInput.keyPressed(key)`; a fake keypad that presses a scripted sequence.
2. Add `message(text)` to the display contract; the fake records the message line apart from the report fields.

**Test level:** contract: each port's suite runs against its fake here and against the real adapter later.

**Check it:** The contract suites pass on the fakes.

**You should see:** Green suites; the fake display keeps the nine values while the message line changes.

**If it does not work:** If a fake needs behaviour the real device cannot give, the port is wrong: raise it before going on.

**Commit:**

```text
feat(UC-003): declare key input and the message line

Keys in, messages out, testable without hardware.

Refs: UC-003, AC-003-01, AC-003-06
```

**Next:** S-03, The lookup and its time-outs, on fakes.

### S-03 The lookup and its time-outs, on fakes

**Why:** Now the use case: keys through the controller to the lookup, and the 5 s and 10 s time-outs on the tick.

**Where it sits:** weather · core (`KeypadController, LookupExtremeService`), driving port `weather.KeyInput`, `weather.Tick`.

**What we do:**

1. Build `KeypadController.keyPressed` handing keys to the current mode's handler.
2. Build `LookupExtremeService` (ask, pick, expire).
3. Test the key count for every primary (AC-003-05), the clearing (AC-003-06, AC-003-07) and the refresh when a new extreme arrives (AC-003-08).

**Test level:** unit: the use case on fakes.

**Check it:** AC-003-05, AC-003-06, AC-003-07, AC-003-08 pass on fakes.

**You should see:** Each lookup shown after 2 key presses; cleared after 10 s.

**If it does not work:** If the message line hides a report field, the LCD layout gives them the same area: fix the fake first.

**Commit:**

```text
feat(UC-003): look up a 24-hour high or low

FR-008, in two key presses (NFR-004).

Refs: UC-003, AC-003-05, AC-003-06, AC-003-07, AC-003-08
```

**Next:** S-04, The real keypad adapter, and the LCD message line.

### S-04 The real keypad adapter, and the LCD message line

**Why:** The real devices this use case touches, each through the contract suite its fake already passes.

**Where it sits:** weather · adapters `adapters/inbound/keypad`, `adapters/outbound/lcd`.

**What we do:**

1. Once their ADRs are accepted, build or extend these adapters: the keypad adapter (OPEN-012) and the LCD adapter's message line.
2. Run the contract suites against each.

**Test level:** integration: each real adapter through its contract suite.

**Check it:** The suites pass on each real adapter.

**You should see:** Green contract suites on the real devices.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-003): add the keypad adapter and the message line

Every device behind its own adapter (NFR-006).

Refs: UC-003, AC-003-01, AC-003-04
```

**Next:** S-05, Wiring and every criterion end to end.

### S-05 Wiring and every criterion end to end

**Why:** At C2 each criterion must be proved at integration level or higher; this step runs them all on the wired station.

**Where it sits:** weather · composition root: the one place that wires adapters to ports.

**What we do:**

1. Wire the adapters to the ports in the composition root, beside UC-001's wiring.
2. Write one acceptance test per criterion, named `test_ac_003_NN_...`, in `tests/acceptance`.

**Test level:** acceptance: each criterion on the wired station.

**Check it:** All 11 criteria pass.

**You should see:** 11 green acceptance tests.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-003): wire and prove UC-003 end to end

Proves each criterion at the level C2 asks.

Refs: UC-003, AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08, AC-003-09, AC-003-10, AC-003-11
```

**Next:** the log, then `/vbench:verify` once the blocked steps are unblocked and built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-003 and its criteria approved by a person: **not yet** (draft) |
| D2 Structure | the weather hexagon; every port used is on the hexagons page already |
| D3 Design | the use case's Analysis and Design sections and its six diagrams |
| D4 Code | S-01, S-03: behind the weather hexagon's ports, each class naming `Realises UC-003` |
| D5 Unit and integration | S-01 to S-04 |
| D6 System | S-05: each criterion run end to end |
| D7 Static | lint, types and the whole suite green before each commit |
| D8 Trace | `check.py` and `coverage.py` after the last step |

## Findings and references

None yet: no research was approved for this trial, so no source was opened.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Build the shared keypad controller in this plan, the first keypad use case? | yes | assumed: yes |
| 2026-12-25 | Build the adapters whose technology is still open? | no: block them and offer /vbench:adr | assumed: block them |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-003 on this plan? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: Gate 2: run /vbench:review-usecase UC-003 on the changed plan? | yes | assumed: no (no one could run or pay for it in this trial) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-04 blocked`, 2026-12-25. The keypad adapter (open-012) and the lcd adapter's message line: no technology chosen (Choices still open on the hexagons page). `/vbench:adr` offered, not started.
- `S-05 blocked`, 2026-12-25. The wiring needs the real adapters of S-04, and UC-001's wiring (its S-08).
- `CR-001`, 2026-12-25, approved (assumed yes). Rainfall: S-01 adds the `RAIN` key, `HIGH` then `RAIN` from `RainfallTotal.rateHigh()` (UC-001's S-09), `LOW` then `RAIN` ignored, and the no-rain and no-data lines; S-03's AC-003-05 gains the rainfall high; S-05 proves AC-003-01 to AC-003-11. The `RAIN` key is assumed (OPEN-017). The plan is back to proposed for approval. See [CR-001](../../changes/CR-001-add-rainfall.md).
