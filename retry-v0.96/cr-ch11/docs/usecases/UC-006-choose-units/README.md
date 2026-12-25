---
id: UC-006
uid: 01a2abd7-e0cf-7bda-8597-30b0056cc61c
type: usecase
title: Choose units
level: user-goal
actor: Weather watcher
secondary_actors: [Keypad, Display, NonVolatileStore]
contexts: [weather]
concepts: [StationSettings, Units, KeypadMode, WeatherReport, Keypad, Display, NonVolatileStore]
extends:
needs: [UC-002]
requirement: [REQ-006, REQ-008, REQ-011]
realises: [FR-011, FR-013]
status: draft
---

# UC-006: Choose units

## Goal

Every value is shown in metric or imperial units, as the watcher chose, and stays so after a power cut.

**Trigger:** the watcher presses `MODE` while the KeypadMode is `Normal`.

## Preconditions

- The station has started (UC-007); the KeypadMode is `Normal`.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what
is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-006-analysis-class.puml) ·
[robustness](diagrams/uc-006-robustness.puml)

The keys are assumed (OPEN-012). The keypad controller is shared:
[KeypadMode lifecycle](../../ontology/weather/diagrams/keypad-mode-states.puml).

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `keyPressed(key)` | 1, 2 | KeypadMode `Normal` | KeypadMode is `ChoosingUnits`; the chosen Units are shown | AC-006-01 |
| `keyPressed(key)` | 3 | KeypadMode `ChoosingUnits` | the other Units are shown | AC-006-01 |
| `keyPressed(key)` | 4 | KeypadMode `ChoosingUnits` | StationSettings holds the Units shown and is saved whole; the next report and lookups use them; KeypadMode is `Normal` | AC-006-01, AC-006-03, AC-006-04 |
| `onTick()` | 3a | KeypadMode `ChoosingUnits` | after 30 s with no key, KeypadMode is `Normal` and the Units are unchanged | AC-006-02 |

## Design

The classes that do the work, each in the core, a port or an adapter of the [weather hexagon](../../architecture/hexagons.md#weather).
Diagrams: [design sequence](diagrams/uc-006-design-sequence.puml) · [design class diagram](diagrams/uc-006-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive a key and pass it to the mode's handler | KeypadController | application | mechanism: keypad modes | one controller for every keypad use case |
| run the choice | ChooseUnitsService | application | controller | it is the use case |
| hold the chosen Units | StationSettings | domain | information expert | it is the record of the choice |
| convert only when showing | Units | domain | mechanism: units at the edge | stored values never change (RULE-007) |
| save StationSettings whole at once | `weather.StorePort` | port | mechanism: keeping | FR-013 |
| abandon after 30 s with no key | Schedule | application | mechanism: tick schedule | time-outs run on the same beat |
| show the choice on the message line | `weather.DisplayPort` | port | mechanism: showing | the nine values stay on screen |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing |
| What else runs at the same time? | UC-002 builds a report each second: the Units change between jobs, so a report is wholly in the old or the new Units. UC-001 is not touched: Readings stay in SI units. |
| How consistent is it? | StationSettings is changed and saved whole in one job |
| What if a part crashes mid-way? | a cut during the save leaves the old Units (keeping mechanism) |
| What does the actor see while waiting? | "UNITS METRIC" or "UNITS IMPERIAL" on the message line |
| What does it cost? | one save |
| Pattern and decision | none |

## Main success scenario

1. The watcher presses `MODE`; the system shows the menu.
2. The watcher moves to `UNITS` with `UP` or `DOWN` and presses `ENTER`. The KeypadMode is `ChoosingUnits`; the
   system shows the chosen Units, "UNITS METRIC".
3. The watcher presses `UP` or `DOWN`; the system shows the other choice, "UNITS IMPERIAL".
4. The watcher presses `ENTER`. The system keeps the Units in StationSettings, saves it, and the KeypadMode is
   `Normal`. The next report and every lookup show values in the new Units.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-006-sequence.puml) · [use case overview](../diagrams/use-cases.puml) ·
[state view](diagrams/uc-006-state.puml)

```mermaid
flowchart TD
  S1["1. MODE"] --> S2["2. UNITS, ENTER"]
  S2 --> S3["3. UP / DOWN"]
  S3 --> S4["4. ENTER: saved"]
  S3 -- "3a. CANCEL or 30 s" --> E3a["Units unchanged"]
```

## Extensions

- **3a.** The watcher presses `CANCEL`, or 30 s pass with no key: the KeypadMode is `Normal` and the Units are
  unchanged.

## Postconditions

- On success: StationSettings holds the new Units, saved; values are shown in them.
- On any failure: the Units are as they were.

## Business rules

- RULE-007.

## Acceptance criteria

In [UC-006.feature](UC-006.feature).

## Open questions

- OPEN-012: the keys are assumed
- OPEN-016: rainfall units on their own switch or not

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | One choice for all values, or a unit per measurement? | one choice | assumed, not asked: one choice |
| 2026-12-25 | Units at first start? | metric | assumed, not asked: metric |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-006 first? | yes | assumed: no (no one could run or pay for it in this trial) |
| 2026-12-25 | Approve UC-006? | yes | not asked: no one could answer; left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: does rainfall follow the metric or imperial choice, or have its own? | follow it: millimetres or inches | assumed, not asked: as recommended (OPEN-016) |
| 2026-12-25 | CR-001: Gate 1: run /vbench:review-usecase UC-006 first? | yes | assumed: no (no one could run or pay for it in this trial) |
