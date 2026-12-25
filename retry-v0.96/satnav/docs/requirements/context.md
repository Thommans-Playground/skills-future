---
updated: 2026-12-25
status: draft
---

# System context

What every requirement is read against. Drafted from the brief ([note](../notes/2026-12-25-satnav-brief.md)); every fact is `assumed` until the customer checks it.

## Purpose

Let anyone with a receiver know their position on the earth, whatever the place, time of day or weather, from
satellite broadcasts. Provide that service effectively and affordably: operate it around the clock and keep it in
service over a long life.

## Scope and boundary

The system is the space segment (the satellites) and the ground segment (control centres, monitoring stations, uplink
stations and their power and communications). Users' receivers, operators and maintainers are outside it: the system
serves them.

```mermaid
flowchart LR
  U["User with a receiver"]
  O["Operator"]
  M["Maintainer"]
  subgraph S["Satellite navigation system (what we build)"]
    SP["Space segment: satellites"]
    GS["Ground segment: control, monitoring, uplink"]
  end
  LP["Launch provider"]
  PW["Purchased power"]
  CM["Purchased communications"]
  TR["UTC time laboratory"]
  SP -- "navigation signal" --> U
  O -- "runs, decides" --> GS
  M -- "repairs, updates" --> GS
  GS -- "uploads, commands" --> SP
  GS -- "launch orders" --> LP
  PW -- "primary power" --> GS
  CM -- "primary or backup links" --> GS
  TR -- "UTC reference" --> GS
```

- **In scope:** broadcasting the navigation signal; determining orbits and clocks; uploading navigation data;
  monitoring the signal and warning users; getting satellites into service, keeping them in their slots, handling
  their anomalies, replacing and retiring them; the ground segment's power, communications and control-centre
  redundancy; repairing ground equipment and updating software.
- **Out of scope:** users' receivers and how they compute a position; building and launching the launch vehicle
  (bought from a launch provider); manufacturing satellites; augmentation services and services beyond general
  navigation (the brief keeps to navigation of most general use).
- **External systems:** users' receivers, the launch provider, the purchased power service, the purchased
  communications services, a UTC time laboratory (assumed), the atmosphere and space as the regulated medium.

## Operating environment

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-001 | Users only receive: their number is unlimited and adds no load to the system | all | brief, Users; general knowledge | assumed |
| CTX-002 | Coverage is the whole earth, until the customer decides the coverage area (OPEN-001, OPEN-009) | all | brief, Vision | assumed |
| CTX-003 | The constellation is about 30 satellites in medium earth orbit, until coverage is decided (OPEN-001) | production | general knowledge (comparable systems) | assumed |
| CTX-004 | The system operates 24 hours a day, every day | all | brief, What the system must do | assumed |
| CTX-005 | The ground segment has a prime and a standby control centre, about 20 monitoring stations and about 5 uplink stations spread worldwide | production | general knowledge | assumed |
| CTX-006 | Operators and maintainers are outside the system; the system serves them | all | brief, Users | assumed |
| CTX-007 | Purchased power is the primary supply for ground sites; each site can generate its own power as backup | all | brief, Users and outside systems | assumed |
| CTX-008 | Purchased communications are primary for some links and backup to the system's own for others | all | brief, Users and outside systems | assumed |
| CTX-009 | The atmosphere and space carry ground-space communications; their state affects quality | all | brief, Users and outside systems | assumed |

## Constraints

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-010 | Compatible with international standards | all | brief, Constraints | assumed |
| CTX-011 | Maximal use of commercial off-the-shelf hardware and software | all | brief, Constraints | assumed |
| CTX-012 | Satellite transmissions comply with national and international regulations and treaties | all | brief, Constraints | assumed |
| CTX-013 | Power and communications interfaces follow the existing standards for those services | all | brief, Constraints | assumed |
| CTX-014 | Under 168 hours from the start of launch preparation to a new satellite transmitting; a failed satellite replaced and operational within a week of need | production | brief, Quality targets | assumed |

## Assumptions and dependencies

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-015 | A small central team sets the architecture; most development is subcontracted | all | brief, Context | assumed |
| CTX-016 | Spare satellites are kept ready on the ground and a launch can be called within days (needed for CTX-014; OPEN-008) | production | judged from CTX-014 | assumed |
| CTX-017 | A UTC time laboratory provides the reference the system time is steered to | all | general knowledge | assumed |

## Open questions

- OPEN-001: coverage area, and so the number of satellites
- OPEN-008: spares and launch capacity on standby
- OPEN-009: "whatever the location" against an undecided coverage area
