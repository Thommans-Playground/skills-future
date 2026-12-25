# Plan: UC-006 Start the station

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-006-start-the-station`, made once the plan is approved.
**Proves:** every criterion in [UC-006.feature](UC-006.feature)

Read this from top to bottom, one step at a time. The log at the bottom is kept as you go, with the same step IDs.

## What we are building, and why

The station comes up knowing which devices work, with what it kept before. See [UC-006](README.md), from REQ-009, REQ-010 (FR-015, FR-014).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-009, REQ-010.
- The use cases it needs are done: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds wait for their technology: LCD, clock, flash file, sensor adapters (the platform choice, NFR-004). Steps S-01 to S-03 do not wait.
- No service scaffold: UC-001's plan sets it up.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Sensor rules | weather · core | unit | AC-006-01 | planned |
| S-02 | `Store`, `SensorDevices`, `Clock`, `Display` fakes and contract suites | weather · Store, SensorDevices, Clock, Display | contract | AC-006-01 | planned |
| S-03 | StartStationService on the fakes | weather · core, `weather.Start` | unit | AC-006-01, AC-006-02, AC-006-03, AC-006-04 | planned |
| S-04 | LCD, clock, flash file, sensor adapters adapters | weather · adapters | integration | AC-006-01 | planned |
| S-05 | start-up and wiring, each criterion end to end | weather · composition | acceptance | AC-006-01, AC-006-02, AC-006-03, AC-006-04 | planned |

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 Sensor rules"] --> S02["S-02 `Store`, `SensorDevices`, `C"]
  S02["S-02 `Store`, `SensorDevices`, `C"] --> S03["S-03 StartStationService on the f"]
  S03["S-03 StartStationService on the f"] --> S04["S-04 LCD, clock, flash file, sens"]
  S04["S-04 LCD, clock, flash file, sens"] --> S05["S-05 start-up and wiring, each cr"]
```

## Patterns we use

One adapter per device behind its port (shared mechanism: device wrapping); values kept in standard units and converted only to show (shared mechanism: units).

## Practices we follow

One contract suite for each port; the clock fixed in tests (shared mechanism: the time).

## The steps

### S-01 Sensor rules

**Why:** The rules call nothing, so they come first.

**Where it sits:** weather · core.

**What we do:** The domain behaviour this use case needs: checked(answers). Rules: none new.

**Test level:** unit.

**Check it:** AC-006-01.

**You should see:** the tests for AC-006-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-006): sensor rules` · `Refs: UC-006, AC-006-01`

**Next:** S-02.

### S-02 `Store`, `SensorDevices`, `Clock`, `Display` fakes and contract suites

**Why:** The service needs its outbound ports; a fake and one contract suite per port let the core run without the adapters. Ports already built by an earlier plan are reused, not rebuilt.

**Where it sits:** weather · Store, SensorDevices, Clock, Display.

**What we do:** A port interface, an in-memory fake, and a contract suite the real adapter must also pass.

**Test level:** contract.

**Check it:** AC-006-01.

**You should see:** the tests for AC-006-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-006): store, sensordevices, clock, display fakes and contract suites` · `Refs: UC-006, AC-006-01`

**Next:** S-03.

### S-03 StartStationService on the fakes

**Why:** The use case's logic, tested fast against the fakes.

**Where it sits:** weather · core, `weather.Start`.

**What we do:** `start()`, each meeting its postconditions in the use case's System operations table.

**Test level:** unit.

**Check it:** AC-006-01, AC-006-02, AC-006-03, AC-006-04.

**You should see:** the tests for AC-006-01, AC-006-02, AC-006-03, AC-006-04 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-006): startstationservice on the fakes` · `Refs: UC-006, AC-006-01`

**Next:** S-04.

### S-04 LCD, clock, flash file, sensor adapters adapters

**Why:** The real adapters pass the same contract suites.

**Where it sits:** weather · adapters.

**What we do:** Each adapter passes its port's contract suite against the real thing. Technology waits for the platform choice (NFR-004).

**Test level:** integration.

**Check it:** AC-006-01.

**You should see:** the tests for AC-006-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-006): lcd, clock, flash file, sensor adapters adapters` · `Refs: UC-006, AC-006-01`

**Next:** S-05.

### S-05 start-up and wiring, each criterion end to end

**Why:** Proves the use case as the actor sees it.

**Where it sits:** weather · composition.

**What we do:** The start-up adapter calls `weather.Start`; each scenario in the feature file runs end to end.

**Test level:** acceptance.

**Check it:** AC-006-01, AC-006-02, AC-006-03, AC-006-04.

**You should see:** the tests for AC-006-01, AC-006-02, AC-006-03, AC-006-04 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-006): start-up and wiring, each criterion end to end` · `Refs: UC-006, AC-006-01`

**Next:** done: run the whole suite, then `/vbench:tdd` marks the plan done.

## Log

| Date | Step | What happened |
|---|---|---|
