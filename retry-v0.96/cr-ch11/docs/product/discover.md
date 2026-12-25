---
uid: 01a2abc6-ffbe-77e7-936d-84696e64e3a2
type: product
updated: 2026-12-25
confirmed_by: nobody yet (assumed: the at-a-glance pain)
---

# Discovery: a weather station that reads itself

Worked from [the brief note](../notes/2026-12-25-weather-station-brief.md) and its five requests (REQ-001 to
REQ-005). Nobody has been interviewed: every person and pain below rests on the brief or is marked **guess**. The
four lenses (pain, spark, alternatives, potential) and the sceptic were run here in turn, not as separate agents, so
they are less independent than the skill intends.

## At a glance

| | |
|---|---|
| The idea | A small station that measures the local weather by itself, works out what follows from it, and shows all of it, with the day's extremes, on one screen. |
| The pain | A person who needs the local weather (guess: a home or hobby observer, a grower, a sailor) has to read several instruments, do sums for wind chill and dew point, and remember the overnight extremes. |
| What is special | Nothing unique: it is an ordinary home weather station. Its one strength is that sensors and devices can be swapped without touching the rest (REQ-005). |
| Quick win | Show the derived values (wind chill, dew point, trends) beside the measured ones, so no sums are done (REQ-001, REQ-002). |
| Biggest potential | Keep and share the history beyond 24 hours (guess: a grower or a school would want weeks), which needs storage and a link out. |
| Question to take forward | How might we let a person know the weather now and how it has moved today, at a glance, without reading instruments or doing sums? |

## The problem

A person watching the local weather has to piece it together from separate readings because each instrument shows one
value and none works out the rest, which costs them time, sums and missed overnight extremes (guess, from REQ-001 to
REQ-003).

**Opportunity:** we can make the local weather readable at a glance for that person by measuring, deriving and
keeping the extremes in one device, leading to fewer missed frosts, gusts and pressure drops (guess).

**Why chain:** they misjudge the weather ← they do not see wind chill, dew point or the trend (REQ-001) ← working it
out needs several readings and a sum ← each instrument shows only its own value (guess) ← nobody joins them up (guess)

**Who feels it most:** people who act on the weather at a set time, such as before dawn or before going out on the
water, and so need the overnight extremes (guess).

```mermaid
flowchart LR
  A["Look at each instrument"] --> B["Work out wind chill and dew point"] --> C["Guess the trend from memory"] --> D["Miss the overnight low"]
```

## People

| | Weather watcher | Station keeper |
|---|---|---|
| Who | Reads the station: at home, on a farm or a boat (guess) | Installs, calibrates and repairs it; may be the same person (REQ-004, REQ-005) |
| Today | Reads separate instruments (guess) | Checks instruments against a known reference (REQ-004) |
| Practical job | Know the weather now and today's extremes (REQ-002, REQ-003) | Keep readings accurate and the clock right (REQ-004) |
| Emotional job | Feel sure about going out, or protecting plants (guess) | Trust the numbers (guess) |
| Social job | Be the one who knows the weather (guess) | none found |
| Pains | Sums, memory, missed extremes (guess) | A failed sensor means rework (REQ-005) |
| Gains | One glance (REQ-002) | Swap a part in minutes (REQ-005) |
| In their words | none yet | none yet |

## Who has a say

| Who | Influence | Interest | What we do |
|---|---|---|---|
| The brief's author | high | high | work closely: their brief is the only source |
| Weather watcher | low | high | keep informed (guess: none named) |

## What is good and unique

| Strength | Verdict | Evidence |
|---|---|---|
| All eight measurements and the time on one screen, always | ordinary | REQ-002 |
| Derived values worked out for you | ordinary | REQ-001 |
| High or low with the time it happened, on a key press | better | REQ-003; guess that many cheap units show the value without its time |
| Sensors and devices swapped without touching the rest | better | REQ-005 |
| Calibration against known values by the user | ordinary | REQ-004 |

"Unique" is a judgement from general knowledge, not market research: no web search was approved.

## Top 5 possibilities

| Idea | What it would open up | Value | Effort (guess) | Evidence | Think about |
|---|---|---|---|---|---|
| Show derived values beside the measured ones | No sums for the watcher | high | small | REQ-001, REQ-002 | Which derived value matters most to whom? |
| High or low with its time, in few key presses | Overnight extremes without remembering | high | small | REQ-003 | Is the time of the extreme read as often as the value? |
| Mark a failed sensor plainly instead of showing a wrong value | Trust in what is shown | high | medium | REQ-005, OPEN-004 | Is a blank better than the last good value? |
| A trend shown as an arrow (rising, steady, falling) | A storm warning from pressure, at a glance | medium | small | REQ-001, OPEN-003 | Over how many hours does a trend mean something? |
| Keep weeks of history and send it to a PC or the web | Records for growers, schools, clubs | medium | large | guess | Who would pay for history beyond a day? |

## Top 3 issues

| Issue | What we claim, and where | Why it may not hold | Cheapest check |
|---|---|---|---|
| Who it is for is unknown | That a watcher acts on the overnight extremes (The problem) | Nobody was asked; the brief names no user (OPEN-007) | Ask the brief's author who will use it |
| The derived values may not be wanted | That wind chill and dew point save sums (At a glance) | They are in the brief, but nothing says anyone reads them | Ask two likely users what they look at first |
| Swappable parts may cost more than they save | That REQ-005 is a strength | It adds design work; only worth it if parts really change | Ask how often sensors fail or get replaced |

## What to find out

| Guess | Method | Whom to ask |
|---|---|---|
| Who uses it and acts on the extremes | short interviews | two or three people who keep a home station |

## How might we

1. **How might we let a person know the weather now and how it has moved today, at a glance, without reading
   instruments or doing sums?** — it covers the brief's display, derived values and extremes in one outcome.
2. How might we let the station keeper trust every reading without checking each one by hand?
3. How might we keep the station working when one of its parts fails or is replaced?

## Set aside

- Pain reading "the weather is hard to predict": the brief asks for no forecast.
- Idea: alarms on frost or high wind (not in the brief; a later possibility).
- Idea: a phone app reading the station (not in the brief).
