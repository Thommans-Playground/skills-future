---
uid:
updated: 2026-12-25
status: draft
---

# System context

What every requirement is read against. Drawn from the [brief's note](../notes/2026-12-25-train-traffic-brief.md) and, for payroll, the
[change request's note](../notes/2026-12-25-payroll-change-request.md) ([CR-001](../changes/CR-001-payroll.md));
every fact is `assumed` until the customer checks it.

## Purpose

Plan, route, track and protect every train in the operator's network, and watch the health of each train's onboard
systems, so that the railway carries more traffic at lower cost with safety improved as a by-product. Since CR-001,
also pay the operator's staff, train crew from the time they are actually on duty, without ever getting in the way of
running the trains safely.

## Scope and boundary

Notice what is inside the box: that is ours to specify. Every arrow crossing its edge needs requirements.

```mermaid
flowchart LR
  TP["Traffic planner"]
  D["Dispatcher"]
  TE["Train engineer"]
  MC["Maintenance crew"]
  SO["System operator"]
  PCL["Payroll clerk"]
  TC["Train crew member"]
  subgraph S["Train traffic management system (what we build)"]
    PL["Traffic planning"]
    TM["Traffic monitoring"]
    CA["Collision avoidance"]
    OM["Onboard monitoring"]
    OP["Operations"]
    PY["Payroll"]
  end
  GPS["Navstar GPS"]
  OB["Onboard computer and sensors (existing)"]
  WS["Wayside equipment and interlockings (existing)"]
  NB["Neighbouring operator's traffic system"]
  BK["Bank"]
  TP -- "plans a period" --> PL
  D -- "routes, watches, orders" --> TM
  D -- "orders slow, stop, hold" --> CA
  TE -- "acknowledges routes, orders, alarms" --> OB
  MC -- "records work" --> OM
  SO -- "watches nodes, fails over, restores" --> OP
  GPS -- "position fixes" --> TM
  OB -- "odometry, sensor readings" --> TM
  OB -- "sensor readings" --> OM
  CA -- "brake commands" --> OB
  WS -- "detections, section states" --> TM
  PL -- "route requests" --> WS
  TM -- "train offers and handovers" --> NB
  TC -- "signs on and off duty" --> PY
  PCL -- "keeps pay details, releases pay" --> PY
  PY -- "payments" --> BK
```

- **In scope:** regional traffic plans; train routes; train position and speed; the regional traffic display; track
  sections taken out of service; control of a region by one dispatcher; collision prediction, warning, automatic stop
  and manual orders; onboard sensor monitoring and alarms; failure prediction; maintenance records; exchange with
  neighbouring operators; running the system (node health, failover, backup, logs); payroll for every member of staff:
  train crew duties, hours and overtime, pay each pay period, payslips and payments through the bank (CR-001, kept
  apart from the safety functions: NFR-019).
- **Out of scope:** the vital interlocking logic itself and the onboard automatic train protection already fitted
  (CTX-004, OPEN-003); timetables sold to passengers; freight booking; crew rostering (which crew is planned for which train: payroll takes
  hours from duty sign-on instead, OPEN-020); billing between operators; personnel records beyond pay details.
- **External systems:** Navstar GPS; existing onboard computers and sensors; existing wayside equipment and
  interlockings; neighbouring operators' traffic management systems; the operator's bank (CTX-017).

## Operating environment

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-001 | The system runs on many cooperating computers spread over a wide area: control centres, wayside sites and every train | all | brief, Context | assumed |
| CTX-002 | Trains run at speeds up to 250 mph | all | brief, Qualities | assumed |
| CTX-003 | Navstar GPS is a service the system does not control; its fixes are lost in tunnels, cuttings and stations | all | brief, What the system must do; general knowledge | assumed |
| CTX-004 | Existing onboard computers, sensors, wayside detectors and interlockings stay in service and remain the vital safety layer | all | brief, Qualities (reuse existing equipment); OPEN-003, OPEN-005 | assumed |
| CTX-005 | Neighbouring operators run their own traffic management systems at the network's boundary | all | brief, Qualities | assumed |
| CTX-006 | Each region is controlled from a control centre by dispatchers; a traffic planner plans each region's periods | all | assumed from the brief's functions | assumed |
| CTX-007 | Size: trains, regions, dispatchers and track sections are unknown | all | OPEN-007 | assumed |
| CTX-008 | Project profile: criticality 4, security 3, exposure 2, obligations 3 | all | vbench.yaml; OPEN-002 | assumed |
| CTX-014 | About 6,000 staff are paid every two weeks; about 2,500 of them are train crew | all | change request (CR-001) | assumed |

## Constraints

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-009 | Meet national government and industry standards (which ones: OPEN-001) | all | brief, Constraints | assumed |
| CTX-010 | Use commercial off-the-shelf hardware and software as far as possible | all | brief, Constraints | assumed |
| CTX-011 | Build on existing standards for communications, graphics, networking and sensors | all | brief, Constraints | assumed |
| CTX-015 | Payroll must be in service within 18 months, when the support contract of the machine it runs on now ends | all | change request (CR-001); OPEN-024 | assumed |
| CTX-016 | Pay must meet employment, tax and data-protection law (which: OPEN-023, OPEN-025) | all | change request (CR-001); general knowledge | assumed |

## Assumptions and dependencies

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-012 | Requirements are incomplete and will change; hardware will change during development | all | brief, Context | assumed |
| CTX-013 | Delivered iteratively over several years by a central architecture and integration group and subcontracted teams | all | brief, Context | assumed |
| CTX-017 | Staff are paid by the operator's bank from a payment instruction this system sends (bank and format: OPEN-023) | all | change request (CR-001); general knowledge | assumed |

## Open questions

- OPEN-001: which standards apply
- OPEN-003: what the system may command
- OPEN-005: which existing equipment is reused
- OPEN-007: how big
- OPEN-019: payroll in this system or beside it
- OPEN-020: crews are not known to the system
- OPEN-024: the 18-month date against the plan
