---
uid: 01a2afe7-e7ef-7202-9490-0db63446d86f
type: product
updated: 2026-12-26
status: approved
---

# Strategy

Drafted from the brief ([note](../notes/2026-12-26-train-traffic-brief.md)), [discovery](discover.md) and the
[market page](market.md), which holds no research. Nobody has agreed it; every number nobody gave is `unknown`.

## Vision

A railway where every train in a region is planned, routed, tracked and protected from one live picture, so that more
traffic runs safely at lower cost.

## Positioning

For a railway operator who needs to run more passenger and freight trains safely and predictably at lower cost, the
train traffic management system is a computer-assisted routing and monitoring system that plans each region's traffic,
routes every train within the plan, tracks it to within 10 yards and warns of failures and collisions before they
happen. Unlike the way the operator works today (unknown: [market](market.md), Competitors row 1), it keeps routing,
tracking, train health and collision avoidance on one live picture.

## Who first

| Segment | Why first | What they gain | What it costs them |
|---|---|---|---|
| The operator who sent the brief ([market](market.md), Segments row 1) | It asked for the system | Lower operating costs, better use of resources, safety as a by-product (the brief) | Years of development and integration; reusing what it has where it can (the brief) |

**Unit economics:** lifetime value unknown, cost of winning one unknown: one customer, building for itself.

## Strengths, weaknesses, opportunities, threats

| | Item | What we do about it |
|---|---|---|
| Strength | One live picture shared by every function (discovery, unproven) | Build tracking first, so every function reads the same positions |
| Weakness | No user named and no figure for size or load (OPEN-007, OPEN-008) | Ask the customer before load and access are settled |
| Weakness | Requirements incomplete and changing (the brief) | Deliver in increments behind gates; keep contexts apart so change stays local |
| Opportunity | Off-the-shelf hardware, software and existing standards ([market](market.md), Trends row 2) | Buy and integrate before building |
| Threat | Certification against standards not yet named ([market](market.md), Trends row 1; OPEN-001) | Settle OPEN-001 before the first safety function is designed in detail |
| Threat | Dependence on an outside positioning service (Navstar GPS) | Locate trains with the system's own resources too (OPEN-002) |

## North Star

**Train-hours run on their planned route without a safety intervention**: it moves when routing, tracking and
protection all work, before any cost saving shows in the accounts.

| Input measure | Kind | Leading or lagging | Read from | Baseline | Target | Worked out as | Why this level |
|---|---|---|---|---|---|---|---|
| Trains tracked within 10 yards | breadth | leading | tracking records, checked against survey points | unknown | every train in the region | REQ-005, REQ-014 | Every other function reads positions |
| Routes drawn by the system and accepted unchanged | depth | leading | routing records | unknown | unknown | to be set once a baseline is measured | Shows the routes are trusted |
| Onboard failures predicted before they happened | efficiency | lagging | failure predictions against maintenance records | unknown | unknown | to be set once a baseline is measured | Shows prediction earns its place (REQ-004) |

**Balancing measure:** collision-avoidance interventions per million train-miles, which must not rise as traffic grows.

## Objectives

| Objective | Key result | Baseline | Target | By |
|---|---|---|---|---|
| Know where every train in a first region is | Share of trains in the region tracked within 10 yards | unknown | all of them | unknown |
| Route a first region's trains from one live picture | Share of trains routed by the system | unknown | unknown | unknown |

## Open questions

- OPEN-007: how big the network is
- OPEN-008: who the users are
- OPEN-001: which standards apply
