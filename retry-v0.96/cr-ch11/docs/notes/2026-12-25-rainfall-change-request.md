---
uid: 01a2add0-ef01-7e6f-a1c3-bfca8495771b
type: note
date: 2026-12-25
with: [customer (name not given)]
about: The customer's change request to add a rain gauge and show, look up and calibrate rainfall
---

# Rainfall change request

A message from the customer, filed 2026-12-25. The message itself stays out of git, in `docs/inbox/filed/`.

## As restated

- Users want to know how much rain has fallen, besides what the station already measures (REQ-011).
- Add a rain gauge to the station. The gauge planned is a tipping bucket that tips once for each 0.01 in (0.25 mm) of
  rain (REQ-011, CTX-014).
- Rainfall is shown on the display at all times, with the other readings (REQ-011).
- The user can switch rainfall between inches and millimetres (REQ-011).
- As with the other readings, users can look up the highest value over the last 24 hours and when it happened
  (REQ-011).
- The maintainer can calibrate the gauge against a known amount of water (REQ-011).

## To check

- 0.01 in is 0.254 mm, not 0.25 mm: the gauge's nominal tip is taken as 0.254 mm, and calibration corrects the rest.
- "How much rain has fallen" names no period: since midnight, the last 24 hours, or since someone reset it
  (OPEN-014).
- "The highest value over the last 24 hours" of an amount that only grows needs a meaning: the highest rain rate is
  assumed (OPEN-015). No low was asked for, and a low of rainfall would always be nothing.
- Inches or millimetres for rainfall alone, or with the metric or imperial choice the station already has (OPEN-016).
- The keypad is given hardware: it may have no key for rain (OPEN-017).
- A tipping bucket says nothing when it is blocked: no tips looks like no rain (OPEN-018). It does not measure snow
  unless heated (OPEN-019).
- The brief asked that a sensor be added without disturbing the rest (NFR-006); a new kind of measurement changes the
  core too (OPEN-020).

## Impact

Filed as [CR-001](../changes/CR-001-add-rainfall.md), size XXL: it changes the display requirement, the ontology,
the architecture, every use case and every build plan. The CR's Impact section is the full report.

```mermaid
flowchart LR
  I["Add a rain gauge"] --> R["REQ-011, FR-016 to FR-021, NFR-008"]
  I --> D["FR-007 dropped, FR-018 replaces it"]
  I -. "judged" .-> O["Sensor, Calibration, RULE-001, RULE-008, new RainfallTotal"]
  I -. "judged" .-> U["UC-001 to UC-008 and their plans"]
```

## Follow-through

| Item | Kind | Filed as | Touches | Next | Done so far |
|---|---|---|---|---|---|
| Rainfall: measure, show, look up, calibrate | ask | [REQ-011](../requirements/weather-monitoring.md), [CR-001](../changes/CR-001-add-rainfall.md) | UC-001 to UC-008 | approval of the drafts, then /vbench:build-plan for each use case | capture, change-request 2026-12-25: requirements, ontology, architecture, use cases and plans redrafted |
| Questions from the check | open item | [OPEN-014 to OPEN-021](../project/open.md) | REQ-011 | decide | capture 2026-12-25 |
