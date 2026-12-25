---
id: UC-010
uid: 01a2adda-549e-73c7-a7ed-237b7f261c90
type: usecase
title: Keep a ground site powered
level: system-step
actor: none
secondary_actors: [Purchased power supply, Operator]
contexts: [ground, operations]
concepts: [GroundSite, GroundEquipment, PowerGrid, Alert]
extends:
needs: []
requirement: [REQ-007]
realises: [FR-033, FR-034, FR-035, NFR-024, NFR-008, NFR-010]
status: draft
---

# UC-010: Keep a ground site powered

## Goal

The critical equipment at a ground site keeps running through a failure of the purchased power, on the site's own backup, and goes back to purchased power once it is stable, with no operator needed.

**Trigger:** The power monitor at a site sees the purchased power fail.

## Preconditions

- The site is `OnPurchasedPower`.
- Its backup generation is serviceable and fuelled.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-010-analysis-class.puml) · [robustness](diagrams/uc-010-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `reportPowerLoss(site)` | 1, 2, 3 | the site is `OnPurchasedPower` | the site `OnBackupPower`; batteries carry the load until backup generation takes it; the operator alerted | AC-010-01, AC-010-02 |
| `reportPowerRestored(site)` | 4, 5 | the site is `OnBackupPower` or `Unpowered` | after a stable period, the site `OnPurchasedPower` | AC-010-03 |
| `reportFuelLevel(site, level)` | 3a | the site is `OnBackupPower` | below the alert level, the operator alerted; when exhausted, the site `Unpowered` | AC-010-04, AC-010-05 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Ground hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-010-design-sequence.puml) · [design class diagram](diagrams/uc-010-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive power reports | KeepSitePoweredService | application | controller | it is the use case |
| decide the switch and track the supply | GroundSite | domain | information expert | RULE-015 |
| switch the supply | PowerControl | port | mechanism: failover | the switchgear acts; the core decides |
| keep sites | GroundSites | port | mechanism: keeping |  |
| alert the operator | AlertSink | port | mechanism: alerting |  |
| time the stable period | Clock | port | mechanism: time |  |
| tell others of the fault | EventPublisher | port | mechanism: events |  |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | One site at a time; each site's agent owns its own switch. |
| What else runs at the same time? | Several sites may lose power at once (a regional grid failure): each switches on its own. UC-011 may fail the links of the same site at the same time. UC-012 may have the site's generator out of service: then the site has no twin for power and the operator is alerted before the work starts (RULE-011). |
| How consistent is it? | One site, one transaction. |
| What if a part crashes mid-way? | The switch is made by the switchgear on its own if the site agent is down (the batteries carry the load); the agent reads the state on restart. |
| What does the actor see while waiting? | The operator sees the site's supply and fuel. |
| What does it cost? | Fuel and generator upkeep. |
| Pattern and decision | none |

## Main success scenario

1. The power monitor at a site sees the purchased power fail.
2. The site's batteries carry the critical equipment with no interruption.
3. The system starts the backup generation and switches the site to it within 60 s, and alerts the operator on duty.
4. The power monitor sees the purchased power restored.
5. After the purchased power has been stable for the agreed period (assumed: 15 minutes), the system switches the site back to it and stops the backup generation.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-010-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [GroundSite lifecycle](../../ontology/ground/diagrams/ground-site-states.puml) · [how GroundSite moves here](diagrams/uc-010-state.puml)

```mermaid
flowchart TD
  S1["1. The power monitor at a site sees the purchased power fail."]
  S2["2. The site's batteries carry the critical equipment with no in"]
  S3["3. The system starts the backup generation and switches the sit"]
  S4["4. The power monitor sees the purchased power restored."]
  S5["5. After the purchased power has been stable for the agreed per"]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S4 --> S5
  S3 -- "3a. The backup fuel falls below its alert le" --> E0["the system alerts the operator with the hours of fuel l"]
  S3 -- "3b. The backup fuel is exhausted" --> E1["the site is unpowered; its equipment's twins at other s"]
  S3 -- "3c. The backup generation does not start" --> E2["the batteries carry the load; the system alerts the ope"]
  S5 -- "5a. The purchased power fails again during t" --> E3["the site stays on backup and the period starts again"]
```

## Extensions

- **3a.** The backup fuel falls below its alert level: the system alerts the operator with the hours of fuel left
- **3b.** The backup fuel is exhausted: the site is unpowered; its equipment's twins at other sites carry the functions (NFR-008); the operator and supervisor are alerted
- **3c.** The backup generation does not start: the batteries carry the load; the system alerts the operator at once with the battery time left
- **5a.** The purchased power fails again during the stable period: the site stays on backup and the period starts again

## Postconditions

- On success: the critical equipment never lost power; the site is back on purchased power.
- On any failure: a site that loses all power has its functions carried by twins elsewhere.

## Business rules

- RULE-015: critical equipment is always powered.

## Acceptance criteria

In [UC-010.feature](UC-010.feature).

## Open questions

- OPEN-003: what failures the system handles alone
- OPEN-002: power switchover time is a suggestion

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | How long must purchased power be stable before switching back? | 15 minutes | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-010 first? | yes | not asked: nobody could answer; left for the user |
