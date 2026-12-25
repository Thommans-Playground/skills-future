---
uid: 01a2adc0-23d5-7b67-b754-67e7b7d25810
type: product
updated: 2026-12-25
status: draft
---

# Plan

A draft from the requests (REQ-001 to REQ-009); priorities are proposed, nobody has decided them. The activities run in
the order the system's life runs: put satellites up, keep the broadcast right, watch it, recover from failure, keep the
ground in service.

## Story map

| | Put satellites into service | Keep the broadcast right | Watch the service | Recover from failure | Keep it in service |
|---|---|---|---|---|---|
| First slice | prepare, launch, place and check out a satellite (REQ-003) | compute orbit and clock corrections and upload them to the satellites (REQ-001) | monitor the signals and flag a satellite unhealthy (REQ-008) | operator notified of an anomaly and acts (REQ-002) | switch ground power to backup (REQ-006) |
| Next | | switch ground-space links to a backup path (REQ-007) | warn users when a satellite cannot be trusted (REQ-008) | replace a failed satellite within a week (REQ-004) | diagnose and repair ground equipment (REQ-005) |
| Later | retire a satellite at end of life (new) | | publish service performance (new) | keep the orbit: manoeuvre a satellite back to its slot (new) | upgrade software and add functions (REQ-009) |

## What breaks without each part

| Part | Without it, the user | First slice, later or drop |
|---|---|---|
| Satellite into service | cannot start: nothing transmits | first slice |
| Orbit and clock upload | gets a position that drifts out of accuracy within hours (general knowledge) | first slice |
| Signal monitoring and health | may use a wrong position without knowing | first slice |
| Operator notification | a fault waits until someone looks | first slice |
| Backup ground power | ground stops when purchased power fails, uploads stop | first slice, thin |
| Satellite replacement | service has a gap for months instead of a week | next |
| Ground repair | a fault lingers, redundancy is lost | next |

## What comes before what

Before the use case pages exist, in order: a satellite in service comes first; then the orbit and clock upload, which
needs a satellite to upload to; then monitoring, which needs a signal to watch; then anomaly handling and replacement,
which need monitoring to raise them. Ground power and communications back everything up and can be built alongside.

## Priorities

| Item | ID | Must, Should, Could, Won't | Why |
|---|---|---|---|
| Position anywhere, any time | REQ-001 | Must | the service itself |
| Put a satellite into service in under 168 hours | REQ-003 | Must | nothing transmits without it |
| Operate around the clock, largely automated | REQ-002 | Must | operation is a named function; cost |
| Reliable, accurate, redundant service | REQ-008 | Must | the service guarantee |
| Replace a failed satellite within a week | REQ-004 | Must | named customer target |
| Backup power for the ground | REQ-006 | Must | the brief says must |
| Primary and backup communications | REQ-007 | Must | control of the satellites |
| Easy to maintain | REQ-005 | Should | cost, not service |
| Long-lived and extensible | REQ-009 | Should | shapes the architecture, not this release |
| Publish service performance | new | Could | not asked |
| Retire a satellite at end of life | new | Could | implied by long life; not asked |
| Station-keeping manoeuvres | new | Should | without it a satellite drifts out of its slot (general knowledge) |

## Riskiest assumptions

| Assumption | Cheapest test, and its kind | What would change the plan |
|---|---|---|
| A replacement can be operational within a week of need (REQ-004) | proof of concept: a timed rehearsal of the commissioning steps with a ground spare | if over a week, spares in orbit instead of on the ground, or a renegotiated target |
| Routine uploads can run with no operator confirmation (REQ-002) | ask the customer and regulator; proof of concept of an unattended upload cycle | if every upload needs a person, staffing and the time budget change |
| Accuracy can be held with the upload rate the ground can sustain (REQ-008) | proof of concept: simulate clock and orbit drift against the upload interval | more ground stations or inter-satellite links |

## Hypotheses

> We believe automating the orbit and clock upload cycle for operators will lead to fewer routine interventions. We
> will know we are right when routine interventions reach unknown (to be set from OPEN-005) by the first slice's
> end. We will check it by counting interventions in a simulated week.

| # | Hypothesis | Risk if wrong, and why that level | Threshold | Test | Compared with |
|---|---|---|---|---|---|
| 1 | The commissioning steps fit in 168 hours from launch preparation (REQ-003) | high: the customer named it, and REQ-004 rests on it | under 168 hours | timed rehearsal | baseline only |
| 2 | The upload cycle runs unattended for routine cases (REQ-002) | high: operating cost and staffing rest on it | unknown (OPEN-005) | simulated week | baseline only |
| 3 | Monitoring flags an unhealthy satellite before users are harmed (REQ-008) | high: safety-of-life users | unknown time to alarm (OPEN-002) | injected faults in simulation | baseline only |

## Releases and gates

| Release | What it proves | In it | Exit criteria | If missed |
|---|---|---|---|---|
| 1 First slice | the system can commission a satellite and keep its broadcast right | the first-slice row | hypotheses 1 to 3 met | change course: spares in orbit, more ground sites |
| 2 Recovery | failure is recovered within a week | the next row | a replacement rehearsed in under a week | renegotiate REQ-004 |

Dates are unknown; the next release starts when the gate is met.

**What each release needs inside:**

| Promise to users | Engineering | Compliance and data | Support and sales | People |
|---|---|---|---|---|
| Position from a commissioned satellite | ground control, orbit determination, uplink | spectrum filings, standards | unknown | operators, 24 hours |
| Fast recovery | spares, launch contracts | launch licences | unknown | maintainers |

## Suggested changes

- New request for `/vbench:requirements`: keep a satellite in its slot (station-keeping), from "Recover from failure, Later".
- New request: retire a satellite at end of life (regulation on space debris, general knowledge).
- New request: publish service performance to users.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Which pain sounds most like yours? | service that stays up and accurate at a cost the customer can afford | assumed: the recommended pain |
| 2026-12-25 | Run product-market (web searches)? | no: no web searches are approved | assumed: skipped |
| 2026-12-25 | Do the priorities above stand for this release? | as proposed | assumed: as proposed |
