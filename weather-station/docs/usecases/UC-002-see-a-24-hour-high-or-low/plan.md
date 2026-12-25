# Plan: UC-002 See a 24-hour high or low

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-002-see-a-24-hour-high-or-low`, made once the plan is approved.
**Proves:** every criterion in [UC-002.feature](UC-002.feature)

Read this from top to bottom, one step at a time. The log at the bottom is kept as you go, with the same step IDs.

## What we are building, and why

The watcher sees how high or low one measurement went in the last day, and when. See [UC-002](README.md), from REQ-003, REQ-005 (FR-009, FR-007, NFR-005).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-003, REQ-005.
- The use cases it needs are done: UC-001.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds wait for their technology: LCD, flash file (the platform choice, NFR-004). Steps S-01 to S-03 do not wait.
- No service scaffold: UC-001's plan sets it up.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | DailyExtremes, StationSettings rules | weather · core | unit | AC-002-01 | planned |
| S-02 | `Store`, `Display` fakes and contract suites | weather · Store, Display | contract | AC-002-01 | planned |
| S-03 | ShowExtremeService on the fakes | weather · core, `weather.ShowExtreme` | unit | AC-002-01, AC-002-02, AC-002-03, AC-002-04 | planned |
| S-04 | LCD, flash file adapters | weather · adapters | integration | AC-002-01 | planned |
| S-05 | keypad and wiring, each criterion end to end | weather · composition | acceptance | AC-002-01, AC-002-02, AC-002-03, AC-002-04 | planned |

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 DailyExtremes, StationSettin"] --> S02["S-02 `Store`, `Display` fakes and"]
  S02["S-02 `Store`, `Display` fakes and"] --> S03["S-03 ShowExtremeService on the fa"]
  S03["S-03 ShowExtremeService on the fa"] --> S04["S-04 LCD, flash file adapters"]
  S04["S-04 LCD, flash file adapters"] --> S05["S-05 keypad and wiring, each crit"]
```

## Patterns we use

One adapter per device behind its port (shared mechanism: device wrapping); values kept in standard units and converted only to show (shared mechanism: units).

## Practices we follow

One contract suite for each port; the clock fixed in tests (shared mechanism: the time).

## The steps

### S-01 DailyExtremes, StationSettings rules

**Why:** The rules call nothing, so they come first.

**Where it sits:** weather · core.

**What we do:** The domain behaviour this use case needs: extreme(highOrLow), show(readings). Rules: RULE-001.

**Test level:** unit.

**Check it:** AC-002-01.

**You should see:** the tests for AC-002-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-002): dailyextremes, stationsettings rules` · `Refs: UC-002, AC-002-01`

**Next:** S-02.

### S-02 `Store`, `Display` fakes and contract suites

**Why:** The service needs its outbound ports; a fake and one contract suite per port let the core run without the adapters. Ports already built by an earlier plan are reused, not rebuilt.

**Where it sits:** weather · Store, Display.

**What we do:** A port interface, an in-memory fake, and a contract suite the real adapter must also pass.

**Test level:** contract.

**Check it:** AC-002-01.

**You should see:** the tests for AC-002-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-002): store, display fakes and contract suites` · `Refs: UC-002, AC-002-01`

**Next:** S-03.

### S-03 ShowExtremeService on the fakes

**Why:** The use case's logic, tested fast against the fakes.

**Where it sits:** weather · core, `weather.ShowExtreme`.

**What we do:** `showExtreme(kind, highOrLow)`, each meeting its postconditions in the use case's System operations table.

**Test level:** unit.

**Check it:** AC-002-01, AC-002-02, AC-002-03, AC-002-04.

**You should see:** the tests for AC-002-01, AC-002-02, AC-002-03, AC-002-04 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-002): showextremeservice on the fakes` · `Refs: UC-002, AC-002-01`

**Next:** S-04.

### S-04 LCD, flash file adapters

**Why:** The real adapters pass the same contract suites.

**Where it sits:** weather · adapters.

**What we do:** Each adapter passes its port's contract suite against the real thing. Technology waits for the platform choice (NFR-004).

**Test level:** integration.

**Check it:** AC-002-01.

**You should see:** the tests for AC-002-01 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-002): lcd, flash file adapters` · `Refs: UC-002, AC-002-01`

**Next:** S-05.

### S-05 keypad and wiring, each criterion end to end

**Why:** Proves the use case as the actor sees it.

**Where it sits:** weather · composition.

**What we do:** The keypad adapter calls `weather.ShowExtreme`; each scenario in the feature file runs end to end.

**Test level:** acceptance.

**Check it:** AC-002-01, AC-002-02, AC-002-03, AC-002-04.

**You should see:** the tests for AC-002-01, AC-002-02, AC-002-03, AC-002-04 pass.

**If it does not work:** run the step before it first; write an ISS entry if it is new.

**Commit:** `feat(UC-002): keypad and wiring, each criterion end to end` · `Refs: UC-002, AC-002-01`

**Next:** done: run the whole suite, then `/vbench:tdd` marks the plan done.

## Log

| Date | Step | What happened |
|---|---|---|
