---
uid: 01a2ac37-17b1-79aa-addc-76279f4594a1
type: product
updated: 2026-12-25
status: approved
---

# Strategy

A draft built on guesses: nobody who runs trains has confirmed the pain in [discovery](discover.md), and there is no
market page (`/vbench:product-market` was skipped: no web searches were approved), so the current way and the
segments below come from the brief and general knowledge.

## Vision

Every train in the network runs on a plan that fits, on a route that is safe, watched from end to end, so that the
railway carries more for less without ever trading away safety.

## Positioning

For railway operators who need to carry more traffic at lower cost without losing safety, the train traffic
management system is a distributed traffic control system that plans, routes, tracks and protects every train from
one live picture. Unlike today's separate signalling, timetabling and maintenance tools (guess: no market page), it
joins position, plan and train health so each decision sees all three.

## Who first

| Segment | Why first | What they gain | What it costs them |
|---|---|---|---|
| The customer's own regions, one region first (REQ-004) | the brief is one operator's; one region is the smallest whole unit a dispatcher controls | an accurate live picture and protection in that region | running old and new side by side during the change (guess) |
| Neighbouring operators (REQ-005) | only once a region runs: they need a working boundary | trains known across the boundary | adopting the exchange (OPEN-008) |

**Unit economics:** lifetime value unknown, cost of winning one unknown: a single customer's system, so the measure
that matters is the operating cost saved (OPEN-009).

## Strengths, weaknesses, opportunities, threats

| | Item | What we do about it |
|---|---|---|
| Strength | one live picture shared by routing, protection and health (REQ-002, REQ-003, REQ-006, REQ-008) | build the tracking core first; everything reads it |
| Strength | failure prediction against the journey (REQ-008) | prove accuracy before routing acts on it |
| Weakness | requirements incomplete and changing; hardware changing (note) | hexagons with an adapter per device; small increments |
| Weakness | many subcontracted teams (note) | one architecture group owns the ports and the shared mechanisms |
| Opportunity | existing standards for communications, graphics, networks, sensors (note) | build adapters on them, invent nothing |
| Threat | the safety standards and the regulator's approval (OPEN-001) | name the standards before collision avoidance is designed in detail |
| Threat | off-the-shelf parts may not give full redundancy (OPEN-004) | prove a hot standby pair early |

## North Star

**Train-minutes run on plan, safely**: minutes of train running that followed their planned route and times with no
safety intervention needed. It shows value received by dispatchers and the operator before cost savings show.

| Input measure | Kind | Leading or lagging | Read from | Baseline | Target | Worked out as | Why this level |
|---|---|---|---|---|---|---|---|
| Trains with a live position within 10 yards | breadth | leading | the tracking log | unknown | unknown | measure in the first slice | positions are what every function rests on (REQ-003) |
| Conflicts warned before a person had to see them | depth | leading | the protection log | unknown | unknown | measure in the first slice | early warning is the safety gain (REQ-006) |
| Onboard failures predicted before they stopped a train | efficiency | lagging | maintenance records against failures | unknown | unknown | needs a period of records | the prediction's worth (REQ-008) |

**Balancing measure:** automatic interventions that turned out unnecessary, so protection is not bought with needless
stops.

## Objectives

| Objective | Key result | Baseline | Target | By |
|---|---|---|---|---|
| Dispatchers in the first region trust one live picture | share of trains with a position within 10 yards | unknown | unknown | unknown |
| No collision risk goes unseen in the first region | conflicts warned before the separation limit | unknown | unknown | unknown |

## Open questions

- OPEN-009: the baseline and target for lower operating costs
- OPEN-007: how many trains and regions
