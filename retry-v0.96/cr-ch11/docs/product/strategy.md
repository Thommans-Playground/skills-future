---
uid: 01a2abc7-8bc7-7ac8-b06d-bab25eb2193c
type: product
updated: 2026-12-25
status: approved
---

# Strategy

A draft built on the brief and on guesses: nobody has been interviewed, and the market step
(`/vbench:product-market`) was skipped because no web searches were approved, so there is no market page to cite.

## Vision

Anyone who lives or works by the local weather reads it, and how it moved today, in one glance.

## Positioning

For people who act on the local weather (guess: home observers, growers, sailors) who need the weather now and the
day's extremes, the weather station is a self-contained monitoring device that measures, derives and keeps the 24-hour
extremes on one always-on screen. Unlike separate instruments read one by one, it does the sums and remembers the
extremes, and its sensors can be swapped without touching the rest (REQ-001 to REQ-005).

## Who first

| Segment | Why first | What they gain | What it costs them |
|---|---|---|---|
| A single household or small site with one station (guess) | The brief describes one station with one keypad and one display | The weather and its extremes at a glance | The device and fitting the sensors (unknown) |

**Unit economics:** lifetime value unknown, cost of winning one unknown. Found by: a market search, once approved.

## Strengths, weaknesses, opportunities, threats

| | Item | What we do about it |
|---|---|---|
| Strength | Swappable sensors and devices (REQ-005) | Keep each device behind its own adapter |
| Weakness | No user has been asked; the derived values may go unread | Ask two or three likely users before building beyond the first slice |
| Opportunity | History beyond a day for growers and schools (guess) | Keep as a later possibility |
| Threat | Cheap ready-made stations do the same (guess, not searched) | Run `/vbench:product-market` once searches are approved |

## North Star

**Glances that answer the question**: the share of times a person looks at the station and gets what they came for
(the weather now, or an extreme) without doing anything else. It shows value received, not use.

| Input measure | Kind | Leading or lagging | Read from | Baseline | Target | Worked out as | Why this level |
|---|---|---|---|---|---|---|---|
| Readings shown that are fresh (not stale or missing) | depth | leading | the station's own log | unknown | unknown | measure in the first slice's trial | unknown until a baseline exists |
| High or low lookups finished in few key presses | efficiency | leading | key-press log | unknown | unknown | measure in the first slice's trial | unknown |
| Calibrations needed per month | efficiency | lagging | the station's settings log | unknown | unknown | after a month in use | unknown |

**Balancing measure:** how much the user trusts the readings, asked in a check-in, so freshness is never bought by
showing a wrong value.

## Objectives

| Objective | Key result | Baseline | Target | By |
|---|---|---|---|---|
| A person can read the whole weather at a glance | All eight values and the time shown, fresh, in a trial | unknown | unknown | unknown |

## Open questions

- OPEN-007: who uses the station, and where (decides the first segment)
