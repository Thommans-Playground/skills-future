# Plan: UC-001 Sample the sensors

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-001-sample-the-sensors` (lower case), made once the plan is approved.
**Proves:** AC-001-01 to AC-001-19 (from [UC-001.feature](UC-001.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. Steps marked `blocked` wait for
a technology choice (an ADR): their reason is in the log at the bottom.

## What we are building, and why

Afterwards the station reads every sensor each second, corrects and checks each value, and keeps the rolling 24-hour extremes and the rolling 24-hour rainfall through a power cut. It realises FR-001, FR-006, FR-012, FR-013, FR-016, FR-017, FR-019 and FR-021 from REQ-001, REQ-002, REQ-007, REQ-008 and REQ-011, and is the first plan because it carries the biggest risk: the tick budget (OPEN-009).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: **not yet**, they are all draft. Do not start the build until they and this
  use case are approved.
- The use cases it needs are done, from its `needs:` line: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **no**. Every adapter is in Choices still open on
  [the hexagons page](../../architecture/hexagons.md#choices-still-open); its steps are `blocked` until `/vbench:adr`
  decides it. The steps on the core, the ports and their fakes can go ahead.
- No new service is needed: the station is one program, the [weather hexagon](../../architecture/hexagons.md#weather).
- What was trimmed before writing steps: no separate scheduler library: the job table is a few lines; no database: records are saved whole through the store port.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Sensor corrects and checks a raw value | weather · core | unit | AC-001-02, AC-001-03, AC-001-04, AC-001-12, AC-001-17, AC-001-18 | planned |
| S-02 | Sensor, clock, store and display ports with fakes | weather · `weather.SensorPort`, `weather.ClockPort`, `weather.StorePort`, `weather.DisplayPort` | contract | AC-001-01, AC-001-10 | planned |
| S-03 | Thin slice on fakes: tick, one sensor, the screen, a budget meter | weather · core, `weather.Tick` | unit | AC-001-01, AC-001-11 | planned |
| S-04 | Thin slice on the target: real tick, temperature sensor and display | weather · `adapters/inbound/tick`, `adapters/outbound/temperature`, `adapters/outbound/lcd` | integration | AC-001-11 | blocked |
| S-05 | DailyExtremes: the rolling 24-hour window | weather · core | unit | AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09 | planned |
| S-09 | RainfallTotal: the rolling 24-hour rain and its rate high | weather · core | unit | AC-001-13, AC-001-14 | planned |
| S-06 | Sampling every Sensor, and the minute saves, on fakes | weather · core, `weather.Tick` | unit | AC-001-01, AC-001-10, AC-001-16, AC-001-19 | planned |
| S-07 | The other sensor adapters and the store adapter | weather · `adapters/outbound/pressure`, `humidity`, `wind-vane`, `wind-cups`, `rain-gauge`, `store` | integration | AC-001-01, AC-001-10, AC-001-15, AC-001-16 | blocked |
| S-08 | Wiring and every criterion end to end | weather · composition | acceptance | AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-12, AC-001-13, AC-001-14, AC-001-15, AC-001-16, AC-001-17, AC-001-18, AC-001-19 | blocked |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 Sensor"] --> S02["S-02 ports and fakes"]
  S02 --> S03["S-03 thin slice on fakes"]
  S03 --> S04["S-04 thin slice on target (blocked)"]
  S03 --> S05["S-05 DailyExtremes"]
  S05 --> S09["S-09 RainfallTotal"]
  S09 --> S06["S-06 all sensors, minute saves"]
  S06 --> S07["S-07 other adapters (blocked)"]
  S04 --> S08["S-08 wiring, end to end (blocked)"]
  S07 --> S08
```

## Patterns we use

### Cyclic executive (the tick schedule)

**Pattern:** a cyclic executive: a fixed table of jobs run on a periodic tick. Not in VBench's pattern library; named
here because its problem is real (NFR-002).
**Problem:** six devices, a display and a keypad must all be served on one 1/60 s beat without two jobs ever
seeing each other half-done.
**Candidates:** plain code in the interrupt (too much work in the handler, and races with the keypad); threads per
device (locks for every shared aggregate); a job table run from the main loop.
**Chosen:** the job table, because one job at a time removes every race the use cases found, and the budget can be
measured per tick.
**Look out for:** a job that grows past its share of the tick; the budget meter in S-03 catches it.

### Adapter

**Pattern:** Adapter (VBench pattern library, structural patterns), one per device.
**Problem:** each sensor speaks its own format; the brief asks that a sensor change touch nothing else.
**Candidates:** read each device in the core (its format leaks in); one adapter per device behind `weather.SensorPort`.
**Chosen:** one adapter per device, because NFR-006 asks for exactly that.
**Look out for:** an adapter that starts holding rules (range, calibration): those belong to `Sensor`.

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

### S-01 Sensor corrects and checks a raw value

**Why:** The thin slice below needs one Sensor that turns a raw value into a Reading; this is the rule everything else trusts, and it calls nothing.

**Where it sits:** weather · core (domain object `Sensor`, value objects `Calibration`, `Reading`).

**What we do:**

1. Write a failing test: a temperature Sensor with offset -0.5 °C turns raw 22.0 °C into a Reading of 21.5 °C (RULE-001).
2. Add `Sensor.correct(raw, now)`; then the range check: no answer, 104 % and -3 % give a missing Reading and `Failed` (RULE-002).
3. Add the move back: a `Failed` Sensor given an in-range value becomes `Working`.
4. Add the rain gauge: its raw value times its Calibration factor, 4 tips giving 1.016 mm with none and 1.118 mm with 1.10 (AC-001-12, RULE-001); no tip is 0.0 mm and `Working` (AC-001-18); a counter with no answer is missing and `Failed` (AC-001-17).

**Test level:** unit: pure core logic, no ports.

**Check it:** AC-001-02, AC-001-03, AC-001-04, AC-001-12, AC-001-17 and AC-001-18 pass at unit level; they are proved at integration in S-07.

**You should see:** Nine tests green; `Sensor` imports nothing outside the core.

**If it does not work:** If a missing Reading still carries a number, the "missing values" mechanism is broken: fix `Reading` first.

**Commit:**

```text
feat(UC-001): correct and range-check a raw sensor value

Every Reading the station keeps must be corrected and checked first (RULE-001, RULE-002).

Refs: UC-001, AC-001-02, AC-001-03, AC-001-04, AC-001-12, AC-001-17, AC-001-18, CR-001
```

**Next:** S-02, Sensor, clock, store and display ports with fakes.

### S-02 Sensor, clock, store and display ports with fakes

**Why:** The thin slice and the use case call these ports, so they come before the use case. The fakes let us run time and power cuts on demand.

**Where it sits:** weather · ports `weather.SensorPort`, `weather.ClockPort`, `weather.StorePort` (calls), and `weather.DisplayPort` (a call; only `show` is used here), in the hexagon's `ports/`.

**What we do:**

1. Declare the four ports as the hexagons page names them.
2. Write one contract suite per port; run it against a fake: a scripted sensor, a settable clock, a store that can be cut mid-save, a display that records what it was asked to show.
3. The store contract includes: a save cut halfway leaves the previous whole copy (AC-001-10).

**Test level:** contract: one suite per port, run here against the fake and later (S-05, S-06) against the real adapter.

**Check it:** The contract suites pass on the fakes.

**You should see:** Four green suites; the fake store passes the cut-mid-save test.

**If it does not work:** If the store contract cannot express "cut mid-save", make the fake take a cut point as a parameter.

**Commit:**

```text
feat(UC-001): declare the device ports with fakes and contract suites

The core needs devices it can test without hardware; the suites keep fakes and real adapters honest (NFR-006).

Refs: UC-001, AC-001-01, AC-001-10
```

**Next:** S-03, Thin slice on fakes: tick, one sensor, the screen, a budget meter.

### S-03 Thin slice on fakes: tick, one sensor, the screen, a budget meter

**Why:** The biggest risk in the whole station is the tick budget (OPEN-009, NFR-002): if one tick cannot hold the work, the design changes. So the first thing built runs through every layer with one sensor, one screen and one key, before any breadth.

**Where it sits:** weather · core (`Schedule`, `SamplingService`), driving port `weather.Tick`.

**What we do:**

1. Write a failing test: with the fake temperature sensor, 60 ticks give exactly one read and one kept Reading (AC-001-01 for one sensor).
2. Build `Schedule` behind `weather.Tick`: a job table by tick, nothing run in the interrupt; `SamplingService.sample(now)` for one Sensor.
3. Show the Reading through the fake `DisplayPort` (the smallest form of UC-002 step 6) and pass one key through a stub `KeyInput`, so every kind of input is in the slice.
4. Add a budget meter: each tick records the work it ran; a test fails when a tick holds more than its share (the real time is measured in S-05).

**Test level:** unit: the core on fakes; the real timing needs the target and is S-05.

**Check it:** AC-001-01 for one sensor and the budget meter's test pass.

**You should see:** A green run in which tick 0 reads the temperature, tick 30 shows it, and no tick exceeds the meter's budget.

**If it does not work:** If one tick has to do everything, the job table is wrong: spread the jobs over the 60 ticks.

**Commit:**

```text
feat(UC-001): run the thin slice: tick, one sensor, the screen, one key

Proves on fakes that one beat can carry the work before we build breadth (OPEN-009).

Refs: UC-001, AC-001-01, AC-001-11
```

**Next:** S-04, Thin slice on the target: real tick, temperature sensor and display.

### S-04 Thin slice on the target: real tick, temperature sensor and display

**Why:** Only the target machine can say whether the budget holds. This is the cheapest test of the riskiest assumption in the product plan.

**Where it sits:** weather · adapters: tick adapter (`weather.Tick`), temperature adapter (`weather.SensorPort`), LCD adapter (`weather.DisplayPort`).

**What we do:**

1. Once the ADRs are accepted, build the three adapters and run the S-02 contract suites against them.
2. Run the thin slice on the target for one hour and count missed ticks (AC-001-11).
3. Record the result as the first finding: it decides whether the plan for breadth holds.

**Test level:** integration: real devices through the same contract suites.

**Check it:** AC-001-11 on the target: 0 missed ticks in an hour.

**You should see:** A count of 0 missed ticks.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-001): run the thin slice on the target

The first real answer to OPEN-009.

Refs: UC-001, AC-001-11
```

**Next:** S-05, DailyExtremes: the rolling 24-hour window.

### S-05 DailyExtremes: the rolling 24-hour window

**Why:** With the risk tested, breadth begins. DailyExtremes calls nothing, so it can be built and proved alone.

**Where it sits:** weather · core (aggregate root `DailyExtremes`, value object `Extreme`).

**What we do:**

1. Write a failing test: a Reading of 18.4 °C at 14:32 beats a high of 18.0 °C (AC-001-05).
2. Add `add`, `roll(now)` and `extreme(kind, which)`; then ties keep the later (AC-001-07), a missing Reading is skipped (AC-001-08), a wind extreme keeps the direction (AC-001-09).
3. Add the window: one minute-high and minute-low per primary, dropped after 24 hours (AC-001-06).

**Test level:** unit: pure core logic.

**Check it:** The five criteria pass at unit level.

**You should see:** Five tests green, using a fake clock only through values passed in.

**If it does not work:** If an extreme "sticks" after 24 hours, the window keeps only extremes: it must keep minute entries (data page).

**Commit:**

```text
feat(UC-001): keep the rolling 24-hour extremes

The keypad lookup and the power-cut restore rest on this (RULE-003).

Refs: UC-001, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09
```

**Next:** S-09, RainfallTotal: the rolling 24-hour rain and its rate high.

### S-09 RainfallTotal: the rolling 24-hour rain and its rate high

**Why:** Added by CR-001. Like DailyExtremes it calls nothing, so it is built and proved alone before sampling uses it. It keeps its number so the steps before it keep theirs.

**Where it sits:** weather · core (aggregate root `RainfallTotal`, value object `Extreme`).

**What we do:**

1. Write a failing test: 3.0 mm at 05:00-05:10 yesterday and 2.0 mm at 23:40 yesterday leave 2.0 mm at 05:11 today (AC-001-13, RULE-009).
2. Add `add`, `roll(now)`, `total()` and `rateHigh()`: the window keeps the rain of each minute; the rate at a minute is the rain of the 60 minutes up to it; 25 tips between 03:00 and 03:59 give a high of 6.35 mm/h at 03:59 (AC-001-14); of two equal rates the later is kept.
3. Skip a missing Reading, as DailyExtremes does.

**Test level:** unit: pure core logic.

**Check it:** AC-001-13 and AC-001-14 pass at unit level.

**You should see:** Four tests green; the window never holds more than 1,440 entries.

**If it does not work:** If the high jumps when a minute drops out, the rate is being worked out from minutes outside the window.

**Commit:**

```text
feat(UC-001): keep the rolling 24-hour rainfall and its rate high

The display, the lookup and the restore of rain rest on this (RULE-009).

Refs: UC-001, AC-001-13, AC-001-14, CR-001
```

**Next:** S-06, Sampling every Sensor, and the minute saves, on fakes.

### S-06 Sampling every Sensor, and the minute saves, on fakes

**Why:** Now the use case in full, on the fakes from S-02.

**Where it sits:** weather · core (`SamplingService`, `Schedule`), driving port `weather.Tick`.

**What we do:**

1. Extend the job table to all six Sensors, each once a second, spread over the ticks (AC-001-01).
2. Add a primary's Reading to DailyExtremes and a rainfall Reading to RainfallTotal, except while the rain gauge is being calibrated, when its tips go to the calibration (AC-001-19, RULE-010); save DailyExtremes and RainfallTotal through `weather.StorePort` once a minute.
3. Test with the fake store cut mid-save: the reloaded copy of each is the previous minute's (AC-001-10, AC-001-16).

**Test level:** unit: the use case on fakes.

**Check it:** AC-001-01, AC-001-10, AC-001-16 and AC-001-19 pass on fakes.

**You should see:** Each of the six fake sensors read 60 times a minute; two saves a minute.

**If it does not work:** If saves crowd one tick, give the save its own tick in the table.

**Commit:**

```text
feat(UC-001): sample every sensor and save the extremes each minute

The whole of UC-001 on fakes.

Refs: UC-001, AC-001-01, AC-001-10, AC-001-16, AC-001-19, CR-001
```

**Next:** S-07, The other sensor adapters and the store adapter.

### S-07 The other sensor adapters and the store adapter

**Why:** The rest of the real devices, each through the contract suite its fake already passes.

**Where it sits:** weather · adapters for `weather.SensorPort` and `weather.StorePort`.

**What we do:**

1. Once their ADRs are accepted, build the pressure, humidity, wind vane, wind cups and rain gauge adapters (OPEN-010 for the cups) and the store adapter.
2. Run the S-02 contract suites against each.
3. For the rain gauge adapter, a simulated gauge tipping 2 times a second for 10 minutes gives 1,200 tips counted, none lost or doubled (AC-001-15, NFR-008).

**Test level:** integration: each real adapter through its contract suite.

**Check it:** The suites pass on each real adapter.

**You should see:** Green suites for six adapters.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-001): add the remaining device adapters

Every device behind its own adapter (NFR-006).

Refs: UC-001, AC-001-01, AC-001-10, AC-001-15, AC-001-16, CR-001
```

**Next:** S-08, Wiring and every criterion end to end.

### S-08 Wiring and every criterion end to end

**Why:** At C2 each criterion must be proved at integration level or higher; this step runs them all on the wired station.

**Where it sits:** weather · composition root: the one place that wires adapters to ports.

**What we do:**

1. Wire the real adapters to the ports in the composition root.
2. Write one acceptance test per criterion, named `test_ac_001_NN_...`, in `tests/acceptance`.

**Test level:** acceptance: each criterion on the wired station.

**Check it:** All nineteen criteria pass.

**You should see:** Nineteen green acceptance tests.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-001): wire the station and prove UC-001 end to end

Proves each criterion at the level C2 asks.

Refs: UC-001, AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-12, AC-001-13, AC-001-14, AC-001-15, AC-001-16, AC-001-17, AC-001-18, AC-001-19
```

**Next:** the log, then `/vbench:verify` once the blocked steps are unblocked and built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-001 and its criteria approved by a person: **not yet** (draft) |
| D2 Structure | the weather hexagon; every port used is on the hexagons page already |
| D3 Design | the use case's Analysis and Design sections and its six diagrams |
| D4 Code | S-01, S-03, S-05, S-09, S-06: behind the weather hexagon's ports, each class naming `Realises UC-001` |
| D5 Unit and integration | S-01 to S-07 |
| D6 System | S-08: each criterion run end to end |
| D7 Static | lint, types and the whole suite green before each commit |
| D8 Trace | `check.py` and `coverage.py` after the last step |

## Findings and references

None yet: no research was approved for this trial, so no source was opened.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | First plan after the biggest risk: a thin slice through every layer with one sensor, one screen and one key, testing the tick budget before breadth? | yes | assumed: yes, as S-03 and S-04 |
| 2026-12-25 | Build the adapters whose technology is still open? | no: block them and offer /vbench:adr | assumed: block them |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-001 on this plan? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: Gate 2: run /vbench:review-usecase UC-001 on the changed plan? | yes | assumed: no (no one could run or pay for it in this trial) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-04 blocked`, 2026-12-25. The tick, temperature and LCD adapters have no technology chosen (Choices still open on the hexagons page; OPEN-005). `/vbench:adr` offered, not started.
- `S-07 blocked`, 2026-12-25. The pressure, humidity, wind vane, wind cups and store adapters have no technology chosen (Choices still open; OPEN-005, OPEN-010). `/vbench:adr` offered, not started.
- `S-08 blocked`, 2026-12-25. The wiring needs the real adapters of S-04 and S-07.
- `CR-001`, 2026-12-25, approved (assumed yes). Rainfall: S-01 adds the rain gauge's factor, no-tip and no-answer cases; new S-09 keeps RainfallTotal; S-06 samples six Sensors, keeps tips while calibrating out of the rain and saves RainfallTotal; S-07 adds the rain gauge adapter (NFR-008), blocked like the others until its ADR; S-08 proves AC-001-01 to AC-001-19. The plan is back to proposed for approval. See [CR-001](../../changes/CR-001-add-rainfall.md).
