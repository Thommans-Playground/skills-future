---
uid: 01a2adc0-23d9-758a-86f2-c04027001d01
type: product
updated: 2026-12-25
status: draft
---

# Strategy

A draft built from the brief and its requests (REQ-001 to REQ-009) and the [discovery page](discover.md), which nobody
has confirmed. `/vbench:product-market` was skipped: no web searches are approved, so there is no market page and the
outside view below is general knowledge, marked as such.

## Vision

Anyone with a receiver, anywhere on earth, knows their position at any time and in any weather, from a service the
customer can afford to run and stand behind (REQ-001, REQ-008).

## Positioning

For users on land, at sea and in the air who need to know where they are, the system is a worldwide satellite
navigation service that broadcasts position information around the clock. Unlike the existing systems they use today
(GPS, GLONASS, Galileo in development), it is built to be run largely by automation and to replace a failed satellite
within a week (REQ-002, REQ-004). The difference is unproven: no market page exists.

## Who first

| Segment | Why first | What they gain | What it costs them |
|---|---|---|---|
| General civilian users (land, sea, air) | the brief puts navigation of most general use first (REQ-001) | position anywhere, any time | a compatible receiver (unknown cost) |
| Military users | named in the brief; whether they get a restricted service is open (OPEN-006) | unknown | unknown |

**Unit economics:** the service is broadcast free to receivers in the usual model (general knowledge); revenue and the
cost per user are unknown. What drives cost is known: operating staff and maintenance (REQ-002, REQ-005).

## Strengths, weaknesses, opportunities, threats

| | Item | What we do about it |
|---|---|---|
| Strength | designed for automation and fast replacement from the start (REQ-002, REQ-004) | make both testable early |
| Weakness | coverage, reliability and accuracy have no numbers (OPEN-001, OPEN-002) | get them before sizing the constellation |
| Weakness | very large; most of it built by subcontractors (brief, Context) | a small central team owns the architecture and the interfaces |
| Opportunity | international standards and COTS shorten building (brief, Constraints) | prefer standard interfaces everywhere |
| Threat | spectrum and transmission rules (brief, Constraints) | keep compliance a pass-or-fail requirement |
| Threat | users already have free systems (general knowledge) | compete on dependability, not novelty |

## North Star

**Service availability to specification**: the share of time and places in the coverage area where a user can get a
position that meets the accuracy target. It shows value received by users, before any money moves.

| Input measure | Kind | Leading or lagging | Read from | Baseline | Target | Worked out as | Why this level |
|---|---|---|---|---|---|---|---|
| Healthy satellites transmitting | breadth | leading | constellation status | unknown | unknown (OPEN-001) | the count coverage needs | below it, gaps open |
| Time to restore a failed satellite's slot | efficiency | lagging | satellite records | unknown | under one week (REQ-004) | the customer's own target | the customer's own target |
| Signal-in-space accuracy | depth | leading | monitoring stations | unknown | unknown (OPEN-002) | from user needs | unknown |
| Operator interventions per day | efficiency | leading | operations log | unknown | unknown | from REQ-002 | automation keeps cost down |

**Balancing measure:** wrong-position events not flagged to users (integrity failures), which would rise if
interventions were cut too far.

## Objectives

| Objective | Key result | Baseline | Target | By |
|---|---|---|---|---|
| Prove the system can put a satellite into service and broadcast usable position information | one satellite from launch preparation to transmitting, received by a user | none | under 168 hours (REQ-003) | unknown |
| Prove routine operation needs an operator only for exceptions | operator interventions on routine tasks | unknown | unknown | unknown |

## Open questions

- OPEN-001: coverage area
- OPEN-002: numeric reliability and accuracy targets
- OPEN-006: restricted service for some users
