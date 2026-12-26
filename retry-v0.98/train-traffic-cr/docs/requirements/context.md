---
updated: 2026-12-26
status: draft
---

# System context

What every requirement is read against. Drawn from the customer's brief ([note](../notes/2026-12-26-train-traffic-brief.md));
nothing here is checked yet.

## Purpose

Plan, route, track and protect a railway's trains, and watch their onboard systems, so that the operator lowers its
operating costs, uses its track and trains better, and gains safety as a by-product. Apart from that, and never in its
way, pay the operator's staff, so that payroll survives the end of the machine it runs on today (CR-001).

## Scope and boundary

Every arrow crossing the box's edge needs requirements.

```mermaid
flowchart LR
  P["Traffic planner"]
  D["Dispatcher"]
  M["Maintenance engineer"]
  PO["Payroll officer"]
  CM["Train crew member"]
  subgraph S["Train traffic management system (what we build)"]
    R["Train routing"]
    K["Train tracking"]
    C["Collision avoidance"]
    H["Train health"]
    PY["Crew time and payroll (kept apart)"]
  end
  T["Train: onboard computer and driver"]
  W["Trackside equipment"]
  G["Navstar GPS"]
  N["Neighbouring operators' systems"]
  P -- "plans traffic" --> R
  D -- "approves routes, watches, intervenes" --> S
  M -- "records maintenance" --> H
  R -- "sends routes" --> T
  R -- "sends routes" --> W
  T -- "position, speed, onboard readings" --> K
  W -- "location readings" --> K
  G -- "satellite fixes" --> K
  C -- "alerts, brake commands" --> T
  N -- "trains at the boundary" --> R
  CM -- "signs on and off" --> PY
  PO -- "runs payroll" --> PY
```

- **In scope:** traffic planning, routing, train tracking, traffic monitoring, collision avoidance, onboard
  monitoring, failure prediction and maintenance records (REQ-001 to REQ-008). Payroll for all staff, with train
  crew paid from the hours they actually worked (REQ-017, REQ-018), kept apart from every traffic capability
  (REQ-019).
- **Out of scope:** driving the train (the driver and onboard computer do); ticketing, timetables for the public,
  freight booking; the trackside equipment's own safety interlocking (unknown whether it exists: OPEN-006); crew
  planning (rostering): the system holds no crew plan (OPEN-019).
- **External systems:** Navstar GPS; trains' onboard computers; trackside equipment; neighbouring operators' traffic
  management systems.

The actors are the assumed users (OPEN-008).

## Operating environment

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-001 | The system runs on many cooperating computers spread over a wide area. | all | the brief | assumed |
| CTX-002 | Trains carry passengers and freight, within cities and across borders. | all | the brief | assumed |
| CTX-003 | How many regions, trains, track sections and dispatchers there are is unknown (OPEN-007). | all | the brief | assumed |
| CTX-004 | Each train has an onboard computer that can receive routes and commands and send readings. | all | VBench assumption | assumed |

## Constraints

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-005 | The system meets national government and industry standards (which ones: OPEN-001). | all | the brief | assumed |
| CTX-006 | The system uses commercial off-the-shelf hardware and software as far as possible. | all | the brief | assumed |
| CTX-007 | The system builds on existing standards for communications, graphics, networking and sensors, and pioneers no new technology. | all | the brief | assumed |

## Assumptions and dependencies

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-008 | The requirements are incomplete and will change, and the hardware will change during development. | all | the brief | assumed |
| CTX-009 | Development takes several years, delivered iteratively, with a central architecture and integration group and subcontracted teams. | all | the brief | assumed |
| CTX-010 | Neighbouring operators run their own traffic management systems, which meet ours at the boundary. | all | the brief | assumed |
| CTX-011 | Existing onboard, trackside and communications equipment is to be reused where it can be (OPEN-006). | all | the brief | assumed |
| CTX-012 | The Navstar GPS satellite service is available for train location, except where it cannot reach (OPEN-002). | all | the brief | assumed |
| CTX-013 | Payroll runs today on a machine that is no longer made, whose support contract ends 18 months from 2026-12-26; payroll must be in service in this system before then (OPEN-025). | all | the change request (CR-001) | assumed |
| CTX-014 | About 6,000 staff are paid every two weeks; about 2,500 of them are train crew. | production | the change request (CR-001) | assumed |

## Open questions

- OPEN-001: which standards apply
- OPEN-002: what else locates a train
- OPEN-007: how big the network is
- OPEN-008: who the users are
- OPEN-019: where crews come from, and whether crew planning is wanted
- OPEN-025: payroll within 18 months, against several years for the rest
