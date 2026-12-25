# Plan: UC-001 Keep the weather on the display

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-001-keep-the-weather-on-the-display`, made once the plan is approved.
**Proves:** every criterion in [UC-001.feature](UC-001.feature)

Read this from top to bottom, one step at a time. The log at the bottom is kept as you go, with the same step IDs.

## What we are building, and why

The display always shows the weather now: all eight figures and the time, each right or marked missing. See [UC-001](README.md), from REQ-001, REQ-002, REQ-003, REQ-004, REQ-010 (FR-001, FR-002, FR-003, FR-004, FR-005, FR-006, FR-007, FR-008, FR-013, NFR-002, NFR-003).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-001, REQ-002, REQ-003, REQ-004, REQ-010.
- The use cases it needs are done: UC-006.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds wait for their technology: LCD, clock, flash file, sensor adapters (the platform choice, NFR-004). Steps S-01 to S-03 do not wait.
- Set up the program scaffold with the timer and the composition root as the first commit.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Sensor, DailyExtremes, DerivedMeasures, StationSettings, WeatherReport rules | weather · core | unit | AC-001-01 | planned |
| S-02 | `Clock`, `SensorDevices`, `Display`, `Store` fakes and contract suites | weather · Clock, SensorDevices, Display, Store | contract | AC-001-01 | planned |
| S-03 | KeepWeatherShownService on the fakes | weather · core, `weather.Tick` | unit | AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-12, AC-001-13 | planned |
| S-04 | LCD, clock, flash file, sensor adapters adapters | weather · adapters | integration | AC-001-01 | planned |
| S-05 | timer and wiring, each criterion end to end | weather · composition | acceptance | AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-12, AC-001-13 | planned |

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 Sensor, DailyExtremes, Deriv"] --> S02["S-02 `Clock`, `SensorDevices`, `D"]
  S02["S-02 `Clock`, `SensorDevices`, `D"] --> S03["S-03 KeepWeatherShownService on t"]
  S03["S-03 KeepWeatherShownService on t"] --> S04["S-04 LCD, clock, flash file, sens"]
  S04["S-04 LCD, clock, flash file, sens"] --> S05["S-05 timer and wiring, each crite"]
```

## Patterns we use

One adapter per device behind its port (shared mechanism: device wrapping); values kept in standard units and converted only to show (shared mechanism: units).

## Practices we follow

One contract suite for each port; the clock fixed in tests (shared mechanism: the time).

## The steps

### S-01 Sensor, DailyExtremes, DerivedMeasures, StationSettings, WeatherReport rules

**Why:** The rules call nothing, so they come first.

**Where it sits:** weather · core.

**What we do:** The domain behaviour this use case needs: read(raw, now), add(reading), derive(readings), show(readings), create(figures, now). Rules: RULE-001, RULE-002, RULE-003, RULE-004, RULE-005, RULE-006.

**Test level:** unit.

**Check it:** AC-001-01.

**You should see:** the tests for AC-001-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-001): sensor, dailyextremes, derivedmeasures, stationsettings, weatherreport rules` · `Refs: UC-001, AC-001-01`

**Next:** S-02.

### S-02 `Clock`, `SensorDevices`, `Display`, `Store` fakes and contract suites

**Why:** The service needs its outbound ports; a fake and one contract suite per port let the core run without the adapters.

**Where it sits:** weather · Clock, SensorDevices, Display, Store.

**What we do:** A port interface, an in-memory fake, and a contract suite the real adapter must also pass.

**Test level:** contract.

**Check it:** AC-001-01.

**You should see:** the tests for AC-001-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-001): clock, sensordevices, display, store fakes and contract suites` · `Refs: UC-001, AC-001-01`

**Next:** S-03.

### S-03 KeepWeatherShownService on the fakes

**Why:** The use case's logic, tested fast against the fakes.

**Where it sits:** weather · core, `weather.Tick`.

**What we do:** `tick()`, each meeting its postconditions in the use case's System operations table.

**Test level:** unit.

**Check it:** AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-12, AC-001-13.

**You should see:** the tests for AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-12, AC-001-13 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-001): keepweathershownservice on the fakes` · `Refs: UC-001, AC-001-01`

**Next:** S-04.

### S-04 LCD, clock, flash file, sensor adapters adapters

**Why:** The real adapters pass the same contract suites.

**Where it sits:** weather · adapters.

**What we do:** Each adapter passes its port's contract suite against the real thing. Technology waits for the platform choice (NFR-004).

**Test level:** integration.

**Check it:** AC-001-01.

**You should see:** the tests for AC-001-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-001): lcd, clock, flash file, sensor adapters adapters` · `Refs: UC-001, AC-001-01`

**Next:** S-05.

### S-05 timer and wiring, each criterion end to end

**Why:** Proves the use case as the actor sees it.

**Where it sits:** weather · composition.

**What we do:** The timer adapter calls `weather.Tick`; each scenario in the feature file runs end to end.

**Test level:** acceptance.

**Check it:** AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-12, AC-001-13.

**You should see:** the tests for AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10, AC-001-11, AC-001-12, AC-001-13 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-001): timer and wiring, each criterion end to end` · `Refs: UC-001, AC-001-01`

**Next:** done: run the whole suite, then `/vbench:tdd` marks the plan done.

## Log

| Date | Step | What happened |
|---|---|---|
