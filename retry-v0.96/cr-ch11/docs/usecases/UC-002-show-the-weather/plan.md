# Plan: UC-002 Show the weather

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-002-show-the-weather` (lower case), made once the plan is approved.
**Proves:** AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09, AC-002-10 (from [UC-002.feature](UC-002.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. Steps marked `blocked` wait for
a technology choice (an ADR): their reason is in the log at the bottom.

## What we are building, and why

Afterwards the display shows all nine measurements, the rainfall over the previous 24 hours included, and the time, each under 2 s old, with wind chill, dew point and the two trends worked out. It realises FR-002, FR-003, FR-004, FR-005, FR-012, FR-017 and FR-018 from REQ-001, REQ-002 and REQ-011.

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
- What was trimmed before writing steps: no charting or font library: the LCD adapter owns drawing; the core passes values only.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | WeatherCalculator, WeatherReport and Units | weather · core | unit | AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07 | planned |
| S-02 | Clock and display ports for the report | weather · `weather.ClockPort`, `weather.DisplayPort` | contract | AC-002-01, AC-002-09 | planned |
| S-03 | The report job, once a second, on fakes | weather · core, `weather.Tick` | unit | AC-002-01, AC-002-07, AC-002-08, AC-002-09, AC-002-10 | planned |
| S-04 | The real clock and LCD adapters | weather · `adapters/outbound/clock`, `adapters/outbound/lcd` | integration | AC-002-01, AC-002-09 | blocked |
| S-05 | Wiring and every criterion end to end | weather · composition | acceptance | AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09, AC-002-10 | blocked |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 WeatherCalculator, WeatherRepo"] --> S03["S-03 the use case on fakes"]
  S02["S-02 ports and fakes"] --> S03
  S03 --> S04["S-04 real adapters (blocked)"]
  S04 --> S05["S-05 wiring, end to end (blocked)"]
```

## Patterns we use

No new pattern: the report job runs in the cyclic executive UC-001's plan explains.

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

### S-01 WeatherCalculator, WeatherReport and Units

**Why:** The sums are the rules a watcher acts on, and they call nothing: build and prove them first.

**Where it sits:** weather · core (domain service `WeatherCalculator`, value objects `Trend`, `WeatherReport`, `Units`).

**What we do:**

1. Write failing tests from the tables in AC-002-02 and AC-002-04: wind chill and dew point within 0.5 °C (RULE-004, RULE-005).
2. Add the warm-or-calm rule (AC-002-03) and missing in, missing out (AC-002-07).
3. Add `trend(now, threeHoursAgo)` with the assumed thresholds of 1 °C and 1 hPa, marked as OPEN-003 in a comment (AC-002-05, AC-002-06).
4. Add `WeatherReport.build` and `Units.format` for metric (imperial comes with UC-006).

**Test level:** unit: pure core logic, no ports.

**Check it:** AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07 pass at unit level; proved at integration in the wiring step.

**You should see:** About twenty table rows green.

**If it does not work:** If a value is off by more than 0.5 °C, check the formula's units (km/h, not m/s).

**Commit:**

```text
feat(UC-002): work out wind chill, dew point and trends

The derived values the brief asks for (RULE-004 to RULE-006).

Refs: UC-002, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07
```

**Next:** S-02, Clock and display ports for the report.

### S-02 Clock and display ports for the report

**Why:** The report job calls both ports, so they come before it.

**Where it sits:** weather · ports `weather.ClockPort`, `weather.DisplayPort`, already declared by UC-001's plan where named there; this step adds the operations this use case needs, in the hexagon's `ports/`.

**What we do:**

1. Extend the fake display to record each field drawn, so "only what changed" can be tested.
2. Extend the clock contract with a day roll-over (AC-002-09).

**Test level:** contract: each port's suite runs against its fake here and against the real adapter later.

**Check it:** The contract suites pass on the fakes.

**You should see:** Green contract suites; the fake display lists the fields drawn per second.

**If it does not work:** If a fake needs behaviour the real device cannot give, the port is wrong: raise it before going on.

**Commit:**

```text
feat(UC-002): extend the clock and display ports for the report

The report needs the time and a screen it can test.

Refs: UC-002, AC-002-01, AC-002-09
```

**Next:** S-03, The report job, once a second, on fakes.

### S-03 The report job, once a second, on fakes

**Why:** Now the use case itself, behind the tick, on the fakes.

**Where it sits:** weather · core (`ReportService`), driving port `weather.Tick`.

**What we do:**

1. Add the report job to the Schedule's table, once a second, after the sampling job on the same tick.
2. Build `ReportService.refresh(now)`: derive, build the report, show it.
3. Test: a sensor change reaches the fake display within 2 s (AC-002-08); the nine values and the time are drawn (AC-002-01).
4. Take the rainfall from `RainfallTotal.total()` (UC-001's S-09): 12.7 mm shows "12.7 mm" and no rain "0.0 mm" (AC-002-10); a `Failed` rain gauge shows "---" (AC-002-07).

**Test level:** unit: the use case on fakes.

**Check it:** AC-002-01, AC-002-07, AC-002-08, AC-002-09, AC-002-10 pass on fakes.

**You should see:** The fake display shows the nine values and the time each second.

**If it does not work:** If the report mixes two samplings, the job runs before sampling: fix its place in the table.

**Commit:**

```text
feat(UC-002): show the weather report each second

The always-on display of FR-018.

Refs: UC-002, AC-002-01, AC-002-07, AC-002-08, AC-002-09, AC-002-10, CR-001
```

**Next:** S-04, The real clock and LCD adapters.

### S-04 The real clock and LCD adapters

**Why:** The real devices this use case touches, each through the contract suite its fake already passes.

**Where it sits:** weather · adapters `adapters/outbound/clock`, `adapters/outbound/lcd`.

**What we do:**

1. Once their ADRs are accepted, build or extend these adapters: the clock adapter and the LCD adapter.
2. Run the contract suites against each.

**Test level:** integration: each real adapter through its contract suite.

**Check it:** The suites pass on each real adapter.

**You should see:** Green contract suites on the real devices.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-002): add the clock and LCD adapters

Every device behind its own adapter (NFR-006).

Refs: UC-002, AC-002-01, AC-002-09
```

**Next:** S-05, Wiring and every criterion end to end.

### S-05 Wiring and every criterion end to end

**Why:** At C2 each criterion must be proved at integration level or higher; this step runs them all on the wired station.

**Where it sits:** weather · composition root: the one place that wires adapters to ports.

**What we do:**

1. Wire the adapters to the ports in the composition root, beside UC-001's wiring.
2. Write one acceptance test per criterion, named `test_ac_002_NN_...`, in `tests/acceptance`.

**Test level:** acceptance: each criterion on the wired station.

**Check it:** All 10 criteria pass.

**You should see:** 10 green acceptance tests.

**If it does not work:** Nothing to try yet: this step waits for its ADR. Once decided, if the contract suite fails on the real adapter, compare what the device returns with the fake; write an ISS entry.

**Commit:**

```text
feat(UC-002): wire and prove UC-002 end to end

Proves each criterion at the level C2 asks.

Refs: UC-002, AC-002-01, AC-002-02, AC-002-03, AC-002-04, AC-002-05, AC-002-06, AC-002-07, AC-002-08, AC-002-09, AC-002-10
```

**Next:** the log, then `/vbench:verify` once the blocked steps are unblocked and built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-002 and its criteria approved by a person: **not yet** (draft) |
| D2 Structure | the weather hexagon; every port used is on the hexagons page already |
| D3 Design | the use case's Analysis and Design sections and its six diagrams |
| D4 Code | S-01, S-03: behind the weather hexagon's ports, each class naming `Realises UC-002` |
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
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-002 on this plan? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: Gate 2: run /vbench:review-usecase UC-002 on the changed plan? | yes | assumed: no (no one could run or pay for it in this trial) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-04 blocked`, 2026-12-25. The clock adapter and the lcd adapter: no technology chosen (Choices still open on the hexagons page). `/vbench:adr` offered, not started.
- `S-05 blocked`, 2026-12-25. The wiring needs the real adapters of S-04, and UC-001's wiring (its S-08).
- `CR-001`, 2026-12-25, approved (assumed yes). Rainfall: the report shows nine values, FR-018 in place of the dropped FR-007; S-03 takes the rainfall from RainfallTotal and shows a failed gauge as `---`; S-05 proves AC-002-01 to AC-002-10. The LCD layout must now fit a ninth value (its ADR, still open). The plan is back to proposed for approval. See [CR-001](../../changes/CR-001-add-rainfall.md).
